package com.kyro.gateway.filter;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.http.HttpHeaders;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ServerWebExchange;
import org.springframework.web.server.WebFilter;
import org.springframework.web.server.WebFilterChain;
import reactor.core.publisher.Mono;

/**
 * Adds baseline HTTP security headers to every gateway response (including 401/403/404/429 and
 * fallback responses) without duplicating headers already provided by downstream services.
 */
@Component
@Order(Ordered.HIGHEST_PRECEDENCE)
public class SecurityHeadersFilter implements WebFilter {

  private final boolean apiDocsEnabled;

  public SecurityHeadersFilter(@Value("${app.api-docs.enabled:true}") boolean apiDocsEnabled) {
    this.apiDocsEnabled = apiDocsEnabled;
  }

  @Override
  public Mono<Void> filter(ServerWebExchange exchange, WebFilterChain chain) {
    exchange
        .getResponse()
        .beforeCommit(
            () -> {
              HttpHeaders headers = exchange.getResponse().getHeaders();
              setIfAbsent(headers, "X-Content-Type-Options", "nosniff");
              setIfAbsent(headers, "X-Frame-Options", "DENY");
              setIfAbsent(headers, "Referrer-Policy", "no-referrer");
              setIfAbsent(
                  headers, "Permissions-Policy", "camera=(), microphone=(), geolocation=()");

              String path = exchange.getRequest().getURI().getPath();
              boolean isScalarDocs =
                  apiDocsEnabled && (path.equals("/scalar") || path.startsWith("/scalar/"));
              if (!isScalarDocs) {
                setIfAbsent(
                    headers,
                    "Content-Security-Policy",
                    "default-src 'none'; frame-ancestors 'none'");
              }

              if (isHttpsRequest(exchange)) {
                setIfAbsent(
                    headers, "Strict-Transport-Security", "max-age=31536000; includeSubDomains");
              }
              return Mono.empty();
            });
    return chain.filter(exchange);
  }

  private static void setIfAbsent(HttpHeaders headers, String name, String value) {
    if (!headers.containsKey(name)) {
      headers.set(name, value);
    }
  }

  private static boolean isHttpsRequest(ServerWebExchange exchange) {
    String forwardedProto = exchange.getRequest().getHeaders().getFirst("X-Forwarded-Proto");
    if (forwardedProto != null) {
      String first = forwardedProto.split(",")[0].trim();
      if ("https".equalsIgnoreCase(first)) {
        return true;
      }
    }
    return "https".equalsIgnoreCase(exchange.getRequest().getURI().getScheme());
  }
}
