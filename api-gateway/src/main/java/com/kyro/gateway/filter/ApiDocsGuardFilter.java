package com.kyro.gateway.filter;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ServerWebExchange;
import org.springframework.web.server.WebFilter;
import org.springframework.web.server.WebFilterChain;
import reactor.core.publisher.Mono;

/**
 * Blocks public access to OpenAPI, Swagger, and Scalar documentation endpoints when {@code
 * app.api-docs.enabled=false} (production environments).
 */
@Component
@Order(Ordered.HIGHEST_PRECEDENCE + 1)
public class ApiDocsGuardFilter implements WebFilter {

  private final boolean apiDocsEnabled;

  public ApiDocsGuardFilter(@Value("${app.api-docs.enabled:true}") boolean apiDocsEnabled) {
    this.apiDocsEnabled = apiDocsEnabled;
  }

  @Override
  public Mono<Void> filter(ServerWebExchange exchange, WebFilterChain chain) {
    if (!apiDocsEnabled && isApiDocsPath(exchange.getRequest().getURI().getPath())) {
      exchange.getResponse().setStatusCode(HttpStatus.NOT_FOUND);
      return exchange.getResponse().setComplete();
    }
    return chain.filter(exchange);
  }

  static boolean isApiDocsPath(String path) {
    if (path == null) {
      return false;
    }
    return path.equals("/scalar")
        || path.startsWith("/scalar/")
        || path.contains("/v3/api-docs")
        || path.equals("/swagger-ui.html")
        || path.startsWith("/swagger-ui/");
  }
}
