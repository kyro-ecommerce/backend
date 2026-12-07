package com.kyro.gateway.config;

import static org.junit.jupiter.api.Assertions.assertEquals;

import java.net.InetSocketAddress;
import org.junit.jupiter.api.Test;
import org.springframework.cloud.gateway.filter.ratelimit.KeyResolver;
import org.springframework.mock.http.server.reactive.MockServerHttpRequest;
import org.springframework.mock.web.server.MockServerWebExchange;

class RateLimiterConfigTest {

  private final KeyResolver resolver = new RateLimiterConfig().userKeyResolver();

  @Test
  void usesUserIdWhenPresent() {
    var exchange =
        MockServerWebExchange.from(
            MockServerHttpRequest.get("/api/v1/ai/chat")
                .header("X-User-Id", "42")
                .header("CF-Connecting-IP", "203.0.113.10")
                .build());

    assertEquals("user_42", resolver.resolve(exchange).block());
  }

  @Test
  void prefersCfConnectingIpOverXForwardedForAndRemoteAddress() {
    var exchange =
        MockServerWebExchange.from(
            MockServerHttpRequest.get("/api/v1/ai/chat")
                .header("CF-Connecting-IP", " 203.0.113.10 ")
                .header("X-Forwarded-For", "198.51.100.2, 10.0.0.1")
                .remoteAddress(new InetSocketAddress("172.18.0.5", 12345))
                .build());

    assertEquals("ip_203.0.113.10", resolver.resolve(exchange).block());
  }

  @Test
  void fallsBackToFirstXForwardedForIpWhenCfHeaderMissing() {
    var exchange =
        MockServerWebExchange.from(
            MockServerHttpRequest.get("/api/v1/ai/chat")
                .header("X-Forwarded-For", "198.51.100.2, 10.0.0.1")
                .remoteAddress(new InetSocketAddress("172.18.0.5", 12345))
                .build());

    assertEquals("ip_198.51.100.2", resolver.resolve(exchange).block());
  }

  @Test
  void fallsBackToRemoteAddressWhenProxyHeadersMissing() {
    var exchange =
        MockServerWebExchange.from(
            MockServerHttpRequest.get("/api/v1/ai/chat")
                .remoteAddress(new InetSocketAddress("172.18.0.5", 12345))
                .build());

    assertEquals("ip_172.18.0.5", resolver.resolve(exchange).block());
  }

  @Test
  void fallsBackToAnonymousWhenNoIpAvailable() {
    var exchange = MockServerWebExchange.from(MockServerHttpRequest.get("/api/v1/ai/chat").build());

    assertEquals("ip_anonymous", resolver.resolve(exchange).block());
  }

  @Test
  void clientIpKeyResolverIgnoresUntrustedUserIdHeader() {
    KeyResolver ipOnlyResolver = new RateLimiterConfig().clientIpKeyResolver();
    var exchange =
        MockServerWebExchange.from(
            MockServerHttpRequest.post("/api/v1/auth/login")
                .header("X-User-Id", "forged-attacker-id")
                .header("CF-Connecting-IP", "203.0.113.55")
                .build());

    assertEquals("ip_203.0.113.55", ipOnlyResolver.resolve(exchange).block());
  }
}
