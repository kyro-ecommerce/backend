package com.kyro.exceptions;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertSame;

import java.util.concurrent.TimeoutException;
import org.junit.jupiter.api.Test;
import org.springframework.cloud.client.circuitbreaker.NoFallbackAvailableException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ProblemDetail;

class GlobalExceptionHandlerTest {
  @Test
  void mapsInvalidRequestWithoutFallingThroughTo500() {
    assertProblem(
        new GlobalExceptionHandler().handleInvalidRequest(new Exception()),
        400,
        "INVALID_ARGUMENT");
  }

  @Test
  void mapsNoFallbackAvailableTo503DependencyUnavailableAndPreservesCause() {
    TimeoutException rootCause = new TimeoutException("cart-service timed out");
    NoFallbackAvailableException fallbackEx =
        new NoFallbackAvailableException("No fallback available.", rootCause);

    ProblemDetail problem = new GlobalExceptionHandler().handleUnavailableDependency(fallbackEx);

    assertProblem(problem, 503, "DEPENDENCY_UNAVAILABLE");
    AppException wrapped =
        new AppException(
            HttpStatus.SERVICE_UNAVAILABLE,
            "DEPENDENCY_UNAVAILABLE",
            "Dịch vụ phụ thuộc tạm thời không khả dụng. Vui lòng thử lại.",
            fallbackEx);
    assertSame(fallbackEx, wrapped.getCause());
    assertSame(rootCause, wrapped.getCause().getCause());
  }

  private static void assertProblem(ProblemDetail problem, int status, String code) {
    assertEquals(status, problem.getStatus());
    assertNotNull(problem.getType());
    assertNotNull(problem.getTitle());
    assertNotNull(problem.getDetail());
    assertEquals(code, problem.getProperties().get("code"));
    assertEquals(problem.getDetail(), problem.getProperties().get("message"));
  }
}
