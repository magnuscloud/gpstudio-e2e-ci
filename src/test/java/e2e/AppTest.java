package e2e;

import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

class AppTest {
  @Test
  void body() {
    assertTrue(App.body().contains("ok"));
  }
}
