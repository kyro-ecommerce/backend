package com.kyro.order;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertInstanceOf;
import static org.junit.jupiter.api.Assertions.assertThrows;

import com.kyro.exceptions.GlobalExceptionHandler;
import com.kyro.order.client.CartClient;
import feign.Client;
import feign.Response;
import java.nio.charset.StandardCharsets;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.concurrent.TimeoutException;
import java.util.concurrent.atomic.AtomicLong;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.autoconfigure.EnableAutoConfiguration;
import org.springframework.boot.autoconfigure.amqp.RabbitAutoConfiguration;
import org.springframework.boot.autoconfigure.flyway.FlywayAutoConfiguration;
import org.springframework.boot.autoconfigure.jdbc.DataSourceAutoConfiguration;
import org.springframework.boot.autoconfigure.orm.jpa.HibernateJpaAutoConfiguration;
import org.springframework.boot.autoconfigure.security.servlet.SecurityAutoConfiguration;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.cloud.client.circuitbreaker.NoFallbackAvailableException;
import org.springframework.cloud.openfeign.EnableFeignClients;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.ProblemDetail;
import org.springframework.test.context.TestExecutionListeners;
import org.springframework.test.context.support.DependencyInjectionTestExecutionListener;

@SpringBootTest(
    classes = CartClientResilienceTest.TestConfig.class,
    webEnvironment = SpringBootTest.WebEnvironment.NONE,
    properties = {
      "spring.cloud.config.enabled=false",
      "eureka.client.enabled=false",
      "spring.cloud.openfeign.circuitbreaker.enabled=true",
      "feign.client.config.default.connectTimeout=2000",
      "feign.client.config.default.readTimeout=3000",
      "resilience4j.timelimiter.configs.default.timeoutDuration=4s",
      "resilience4j.timelimiter.configs.default.cancelRunningFuture=true"
    })
@TestExecutionListeners(listeners = DependencyInjectionTestExecutionListener.class)
class CartClientResilienceTest {

  private static final AtomicLong delayMs = new AtomicLong(0);

  @Configuration
  @EnableFeignClients(clients = CartClient.class)
  @EnableAutoConfiguration(
      exclude = {
        DataSourceAutoConfiguration.class,
        HibernateJpaAutoConfiguration.class,
        FlywayAutoConfiguration.class,
        RabbitAutoConfiguration.class,
        SecurityAutoConfiguration.class
      })
  static class TestConfig {
    @Bean
    Client inMemoryCartFeignClient() {
      return (request, options) -> {
        long delay = delayMs.get();
        if (delay > 0) {
          try {
            Thread.sleep(delay);
          } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
          }
        }
        String json =
            """
            {"userId":"1","version":1,"items":[],"totalPrice":100000,"totalSalePrice":100000}
            """;
        return Response.builder()
            .status(200)
            .reason("OK")
            .request(request)
            .headers(
                Map.<String, Collection<String>>of("Content-Type", List.of("application/json")))
            .body(json, StandardCharsets.UTF_8)
            .build();
      };
    }
  }

  @Autowired private CartClient cartClient;

  @Test
  void cartServiceRespondingIn1200msSucceedsWith4sTimeLimiter() {
    delayMs.set(1200);
    CartClient.CartResponse response =
        cartClient.getSelection(1L, new CartClient.CartSelectionRequest(List.of(10L)));
    assertEquals("1", response.userId());
    assertEquals(100000L, response.totalSalePrice());
  }

  @Test
  void cartServiceExceeding4sTimeLimiterReturns503DependencyUnavailable() {
    delayMs.set(4300);
    NoFallbackAvailableException ex =
        assertThrows(
            NoFallbackAvailableException.class,
            () -> cartClient.getSelection(1L, new CartClient.CartSelectionRequest(List.of(10L))));
    assertInstanceOf(TimeoutException.class, ex.getCause());

    ProblemDetail problem = new GlobalExceptionHandler().handleUnavailableDependency(ex);
    assertEquals(503, problem.getStatus());
    assertEquals("DEPENDENCY_UNAVAILABLE", problem.getProperties().get("code"));
  }
}
