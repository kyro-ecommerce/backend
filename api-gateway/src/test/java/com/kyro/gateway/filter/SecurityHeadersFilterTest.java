package com.kyro.gateway.filter;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.mock.http.server.reactive.MockServerHttpRequest;
import org.springframework.mock.web.server.MockServerWebExchange;

class SecurityHeadersFilterTest {

  @Test
  void addsBaselineSecurityHeadersAndHstsOnHttpsRequests() {
    var filter = new SecurityHeadersFilter(false);
    var exchange =
        MockServerWebExchange.from(
            MockServerHttpRequest.get("/api/v1/products")
                .header("X-Forwarded-Proto", "https")
                .build());

    filter.filter(exchange, ex -> ex.getResponse().setComplete()).block();

    HttpHeaders headers = exchange.getResponse().getHeaders();
    assertEquals("nosniff", headers.getFirst("X-Content-Type-Options"));
    assertEquals("DENY", headers.getFirst("X-Frame-Options"));
    assertEquals("no-referrer", headers.getFirst("Referrer-Policy"));
    assertEquals(
        "camera=(), microphone=(), geolocation=()", headers.getFirst("Permissions-Policy"));
    assertEquals(
        "default-src 'none'; frame-ancestors 'none'", headers.getFirst("Content-Security-Policy"));
    assertEquals(
        "max-age=31536000; includeSubDomains", headers.getFirst("Strict-Transport-Security"));
  }

  @Test
  void omitsHstsOnPlainHttpAndDoesNotDuplicateExistingDownstreamHeaders() {
    var filter = new SecurityHeadersFilter(false);
    var exchange =
        MockServerWebExchange.from(
            MockServerHttpRequest.get("http://localhost:8080/api/v1/products").build());

    filter
        .filter(
            exchange,
            ex -> {
              ex.getResponse().getHeaders().add("X-Content-Type-Options", "nosniff");
              return ex.getResponse().setComplete();
            })
        .block();

    HttpHeaders headers = exchange.getResponse().getHeaders();
    assertEquals(1, headers.get("X-Content-Type-Options").size());
    assertNull(headers.getFirst("Strict-Transport-Security"));
  }

  @Test
  void relaxesCspOnlyForScalarDocsWhenDocsEnabled() {
    var filter = new SecurityHeadersFilter(true);
    var exchange = MockServerWebExchange.from(MockServerHttpRequest.get("/scalar").build());

    filter.filter(exchange, ex -> ex.getResponse().setComplete()).block();

    HttpHeaders headers = exchange.getResponse().getHeaders();
    assertEquals("nosniff", headers.getFirst("X-Content-Type-Options"));
    assertNull(headers.getFirst("Content-Security-Policy"));
  }
}
