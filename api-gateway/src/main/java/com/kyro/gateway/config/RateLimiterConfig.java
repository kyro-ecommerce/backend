package com.kyro.gateway.config;

import org.springframework.cloud.gateway.filter.ratelimit.KeyResolver;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;
import org.springframework.http.HttpHeaders;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

@Configuration
public class RateLimiterConfig {

  @Bean
  @Primary
  public KeyResolver userKeyResolver() {
    return exchange -> {
      String userId = exchange.getRequest().getHeaders().getFirst("X-User-Id");
      if (userId != null && !userId.isBlank()) {
        return Mono.just("user_" + userId);
      }
      return Mono.just("ip_" + resolveClientIp(exchange));
    };
  }

  /**
   * IP-only key resolver for unauthenticated routes (such as /api/v1/auth/login) where clients
   * could otherwise forge arbitrary X-User-Id headers to bypass rate limiting.
   */
  @Bean
  public KeyResolver clientIpKeyResolver() {
    return exchange -> Mono.just("ip_" + resolveClientIp(exchange));
  }

  private String resolveClientIp(ServerWebExchange exchange) {
    HttpHeaders headers = exchange.getRequest().getHeaders();

    String cfConnectingIp = headers.getFirst("CF-Connecting-IP");
    if (cfConnectingIp != null && !cfConnectingIp.isBlank()) {
      return cfConnectingIp.trim();
    }

    String xForwardedFor = headers.getFirst("X-Forwarded-For");
    if (xForwardedFor != null && !xForwardedFor.isBlank()) {
      String firstIp = xForwardedFor.split(",")[0].trim();
      if (!firstIp.isBlank()) {
        return firstIp;
      }
    }

    if (exchange.getRequest().getRemoteAddress() != null
        && exchange.getRequest().getRemoteAddress().getAddress() != null) {
      return exchange.getRequest().getRemoteAddress().getAddress().getHostAddress();
    }

    return "anonymous";
  }
}
