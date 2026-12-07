package dev.flowhawk.examples.shop;

import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * A small shop. There is no Flowhawk code here: the OpenTelemetry Java agent instruments Spring and Logback,
 * and the Flowhawk extension tags each request with its flow (see run.sh).
 */
@SpringBootApplication
@RestController
public class ShopApplication {
  private static final Logger log = LoggerFactory.getLogger(ShopApplication.class);

  record Product(String id, String name, int price) {}

  private static final List<Product> PRODUCTS = List.of(
      new Product("p1", "Coffee beans", 14),
      new Product("p2", "Grinder", 89),
      new Product("p3", "Filter papers", 4));

  public static void main(String[] args) {
    SpringApplication.run(ShopApplication.class, args);
  }

  @GetMapping("/products")
  List<Product> products() {
    log.info("listed {} products", PRODUCTS.size());
    return PRODUCTS;
  }

  @PostMapping("/checkout")
  Map<String, String> checkout(@RequestParam(required = false) String card) {
    log.info("checkout started");
    if ("declined".equals(card)) {
      log.warn("payment refused by the card issuer");
      // An unhandled exception is recorded on the request span and shows up in Issues.
      throw new IllegalStateException("card declined");
    }
    return Map.of("order", "ord_" + System.currentTimeMillis());
  }

  @GetMapping("/health")
  String health() {
    return "ok";
  }
}
