package com.kyro.auth.security.oauth2;

import java.security.SecureRandom;
import java.time.Instant;
import java.util.Base64;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * Short-lived, single-use opaque code store so OAuth2 redirects never expose raw JWT access tokens
 * in URL query parameters, browser history, Referer headers, or server logs.
 */
@Component
public class OAuth2CodeStore {

  private static final int CODE_BYTES = 32;

  private final SecureRandom secureRandom = new SecureRandom();
  private final ConcurrentHashMap<String, CodeEntry> storage = new ConcurrentHashMap<>();

  @Value("${app.oauth2.codeTtlSeconds:60}")
  private long codeTtlSeconds = 60L;

  public String issue(String accessToken) {
    if (accessToken == null || accessToken.isBlank()) {
      throw new IllegalArgumentException("Access token must not be blank");
    }
    byte[] bytes = new byte[CODE_BYTES];
    secureRandom.nextBytes(bytes);
    String code = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    Instant expiresAt = Instant.now().plusSeconds(codeTtlSeconds);
    storage.put(code, new CodeEntry(accessToken, expiresAt));
    return code;
  }

  /** Atomically removes and validates a one-time code. */
  public Optional<String> consume(String code) {
    if (code == null || code.isBlank()) {
      return Optional.empty();
    }
    CodeEntry entry = storage.remove(code);
    if (entry == null || Instant.now().isAfter(entry.expiresAt())) {
      return Optional.empty();
    }
    return Optional.of(entry.accessToken());
  }

  @Scheduled(fixedRate = 60_000L)
  public void evictExpiredCodes() {
    Instant now = Instant.now();
    storage.entrySet().removeIf(entry -> now.isAfter(entry.getValue().expiresAt()));
  }

  private record CodeEntry(String accessToken, Instant expiresAt) {}
}
