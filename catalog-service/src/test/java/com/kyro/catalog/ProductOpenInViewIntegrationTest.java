package com.kyro.catalog;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import com.kyro.catalog.client.OrderClient;
import com.kyro.catalog.dto.CreateProductRequest;
import com.kyro.catalog.dto.ProductDTO;
import com.kyro.catalog.messaging.ProductEventPublisher;
import com.kyro.reliability.Outbox;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.autoconfigure.EnableAutoConfiguration;
import org.springframework.boot.autoconfigure.domain.EntityScan;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Import;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.transaction.annotation.Transactional;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.wait.strategy.Wait;

@SpringBootTest(
    classes = ProductOpenInViewIntegrationTest.Config.class,
    properties = {
      "api.prefix=/api/v1",
      "spring.cloud.config.enabled=false",
      "spring.cloud.bootstrap.enabled=false",
      "eureka.client.enabled=false",
      "spring.cloud.discovery.enabled=false",
      "spring.jpa.open-in-view=false",
      "spring.jpa.hibernate.ddl-auto=validate"
    })
class ProductOpenInViewIntegrationTest {
  static final GenericContainer<?> PG =
      new GenericContainer<>("postgres:16-alpine")
          .withEnv("POSTGRES_PASSWORD", "test-only")
          .withExposedPorts(5432)
          .waitingFor(
              Wait.forLogMessage(".*database system is ready to accept connections.*\\n", 2));

  static {
    PG.start();
  }

  @DynamicPropertySource
  static void db(DynamicPropertyRegistry r) {
    r.add(
        "spring.datasource.url",
        () -> "jdbc:postgresql://" + PG.getHost() + ":" + PG.getMappedPort(5432) + "/postgres");
    r.add("spring.datasource.username", () -> "postgres");
    r.add("spring.datasource.password", () -> "test-only");
  }

  @Configuration
  @EnableAutoConfiguration
  @EntityScan("com.kyro.catalog")
  @EnableJpaRepositories("com.kyro.catalog")
  @Import({
    ProductService.class,
    ProductEventPublisher.class,
    Outbox.class,
    AdminProductAnalyticsController.class,
    AdminProductController.class
  })
  static class Config {
    @Bean
    OrderClient orderClient() {
      return mock(OrderClient.class);
    }

    @Bean
    ImageService imageService() {
      return mock(ImageService.class);
    }

    @Bean
    ObjectMapper objectMapper() {
      return new ObjectMapper().registerModule(new JavaTimeModule());
    }
  }

  @Autowired AdminProductAnalyticsController analyticsController;
  @Autowired AdminProductController adminProductController;
  @Autowired OrderClient orderClient;
  @Autowired JdbcTemplate jdbc;
  @Autowired ProductService productService;
  @Autowired ObjectMapper objectMapper;

  @Test
  @Transactional
  void publicColorFilterMatchesOnlyTheRequestedColorIgnoringCase() {
    var ids =
        jdbc.queryForList(
            "select distinct product_id from product_variant where active order by product_id limit"
                + " 2",
            Long.class);
    jdbc.update(
        "insert into product_attribute (product_id, name, value) values "
            + "(?, 'color', 'Test Black'), (?, 'color', 'TEST BLACK'), (?, 'size', 'Test Black')",
        ids.getFirst(),
        ids.getFirst(),
        ids.getLast());
    FilterProduct filter = new FilterProduct();
    filter.setColor(" test BLACK ");
    var page = ProductService.productPageable(0, 1, List.of(), false);
    var result = productService.getProductsWithFilter(page, filter, false);
    assertThat(result.getTotalElements()).isEqualTo(1);
    assertThat(result.getContent()).extracting(ProductDTO::id).containsExactly(ids.getFirst());
    filter.setColor("Test");
    assertThat(productService.getProductsWithFilter(page, filter, false)).isEmpty();
  }

  @Test
  void adminSummaryWorksWithOpenInViewFalseAndMatchesDatabase() throws Exception {
    ResponseEntity<Map<String, Object>> response = analyticsController.getSummary();
    assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
    Map<String, Object> body = response.getBody();
    assertThat(body).isNotNull();

    long expectedProducts = jdbc.queryForObject("select count(*) from product", Long.class);
    long expectedInStock =
        jdbc.queryForObject(
            "select count(distinct product_id) from product_variant where active = true and stock >"
                + " 0",
            Long.class);
    long expectedStock =
        jdbc.queryForObject(
            "select coalesce(sum(stock), 0) from product_variant where active = true", Long.class);
    long expectedInventoryValue =
        jdbc.queryForObject(
            "select coalesce(sum(price * stock), 0) from product_variant where active = true",
            Long.class);

    assertThat(body.get("totalProducts")).isEqualTo(expectedProducts);
    assertThat(body.get("inStock")).isEqualTo(expectedInStock);
    assertThat(body.get("totalStock")).isEqualTo(expectedStock);
    assertThat(body.get("totalInventoryValue")).isEqualTo(expectedInventoryValue);
    assertThat(objectMapper.writeValueAsString(body)).contains("\"inStock\"");
  }

  @Test
  void adminSummaryReturnsZerosWithoutNpeWhenNoActiveVariantsExist() {
    List<Long> activeIds =
        jdbc.queryForList("select id from product_variant where active = true", Long.class);
    jdbc.update("update product_variant set active = false");
    try {
      ResponseEntity<Map<String, Object>> response = analyticsController.getSummary();
      assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
      Map<String, Object> body = response.getBody();
      assertThat(body).isNotNull();
      assertThat(body.get("inStock")).isEqualTo(0L);
      assertThat(body.get("totalStock")).isEqualTo(0L);
      assertThat(body.get("totalInventoryValue")).isEqualTo(0L);
    } finally {
      for (Long id : activeIds) {
        jdbc.update("update product_variant set active = true where id = ?", id);
      }
    }
  }

  @Test
  void topSellingWorksWithOpenInViewFalseWithoutLazyInitializationException() throws Exception {
    Long productId = jdbc.queryForObject("select id from product order by id limit 1", Long.class);
    when(orderClient.getTopSellingProducts(5))
        .thenReturn(List.of(new OrderClient.TopSellingProductResponse(productId, 12L)));

    ResponseEntity<List<Map<String, Object>>> response = analyticsController.getTopSelling(5);
    assertThat(response.getStatusCode()).isEqualTo(HttpStatus.OK);
    assertThat(response.getBody()).hasSize(1);
    assertThat(response.getBody().getFirst().get("id")).isEqualTo(productId);
    assertThat(response.getBody().getFirst().get("quantitySold")).isEqualTo(12L);
    assertThat(objectMapper.writeValueAsString(response.getBody())).contains("\"minSalePrice\"");
  }

  @Test
  void createProductReturnsSerializableProductDtoWithOpenInViewFalse() throws Exception {
    String topCategory =
        jdbc.queryForObject(
            "select name from category where parent_category_id is null order by id limit 1",
            String.class);
    String secondCategory =
        jdbc.queryForObject(
            "select c.name from category c join category p on c.parent_category_id = p.id"
                + " where p.name = ? order by c.id limit 1",
            String.class,
            topCategory);

    ProductVariant variant = new ProductVariant();
    variant.setSku("TEST-OSIV-SKU-001");
    variant.setVariantName("Standard");
    variant.setPrice(5_000_000L);
    variant.setStock(5);
    variant.setActive(true);

    CreateProductRequest request =
        new CreateProductRequest(
            "OSIV Test Product",
            "Description",
            "Detailed review",
            "Kyro",
            10,
            topCategory,
            secondCategory,
            List.of(variant),
            List.of());

    ResponseEntity<ProductDTO> response = adminProductController.createProduct(request);
    assertThat(response.getStatusCode()).isEqualTo(HttpStatus.CREATED);
    assertThat(response.getBody()).isNotNull();
    assertThat(response.getBody().id()).isNotNull();
    assertThat(response.getBody().minPrice()).isEqualTo(5_000_000L);
    assertThat(response.getBody().minSalePrice()).isEqualTo(4_500_000L);

    String json = objectMapper.writeValueAsString(response.getBody());
    assertThat(json).contains("\"OSIV Test Product\"").contains("\"TEST-OSIV-SKU-001\"");
  }
}
