package com.kyro.gateway.filter;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.List;
import java.util.concurrent.atomic.AtomicBoolean;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.mock.http.server.reactive.MockServerHttpRequest;
import org.springframework.mock.web.server.MockServerWebExchange;
import reactor.core.publisher.Mono;

class ApiDocsGuardFilterTest {

  @Test
  void blocksDocsEndpointsWith404WhenDisabled() {
    var filter = new ApiDocsGuardFilter(false);
    for (String path :
        List.of(
            "/scalar",
            "/scalar/",
            "/v3/api-docs",
            "/v3/api-docs/swagger-config",
            "/auth-service/v3/api-docs",
            "/auth-service/v3/api-docs/",
            "/auth-service/v3/api-docs/swagger-config",
            "/auth-service/v3/api-docs.yaml",
            "/catalog-service/v3/api-docs",
            "/swagger-ui.html",
            "/swagger-ui/index.html")) {
      var exchange = MockServerWebExchange.from(MockServerHttpRequest.get(path).build());
      AtomicBoolean forwarded = new AtomicBoolean(false);
      filter
          .filter(
              exchange,
              ex -> {
                forwarded.set(true);
                return Mono.empty();
              })
          .block();
      assertFalse(forwarded.get(), "Expected docs path to be blocked: " + path);
      assertEquals(HttpStatus.NOT_FOUND, exchange.getResponse().getStatusCode());
    }
  }

  @Test
  void allowsNormalApiEndpointsWhenDocsDisabled() {
    var filter = new ApiDocsGuardFilter(false);
    var exchange =
        MockServerWebExchange.from(MockServerHttpRequest.get("/api/v1/products").build());
    AtomicBoolean forwarded = new AtomicBoolean(false);

    filter
        .filter(
            exchange,
            ex -> {
              forwarded.set(true);
              return Mono.empty();
            })
        .block();

    assertTrue(forwarded.get());
  }

  @Test
  void allowsDocsEndpointsWhenEnabled() {
    var filter = new ApiDocsGuardFilter(true);
    var exchange =
        MockServerWebExchange.from(MockServerHttpRequest.get("/auth-service/v3/api-docs").build());
    AtomicBoolean forwarded = new AtomicBoolean(false);

    filter
        .filter(
            exchange,
            ex -> {
              forwarded.set(true);
              return Mono.empty();
            })
        .block();

    assertTrue(forwarded.get());
  }
}
