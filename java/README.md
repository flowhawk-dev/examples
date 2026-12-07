# Java example

A Spring Boot shop with no Flowhawk code in it. The [OpenTelemetry Java agent](https://github.com/open-telemetry/opentelemetry-java-instrumentation) instruments Spring and Logback, and the Flowhawk extension ([`dev.flowhawk:flowhawk-sdk`](https://central.sonatype.com/artifact/dev.flowhawk/flowhawk-sdk)) tags each request with its flow and sends with your key. Java 17 or later and Maven.

## Run it

Set `FLOWHAWK_API_KEY`, `FLOWHAWK_CONTROL_URL`, `OTEL_EXPORTER_OTLP_ENDPOINT` and `FLOWHAWK_ENVIRONMENT` as the [main README](../README.md#before-you-start) says, then:

```sh
./run.sh
```

`run.sh` downloads the agent and the extension into `agent/` the first time, builds the app with Maven and starts it with both. In another terminal, `../traffic.sh` sends a few minutes of requests. The service shows up in Flowhawk as `shop-java`.

To do the same in your own app, add the two `-javaagent` and `-Dotel.javaagent.extensions` flags from `run.sh` to however you start Java.

Guide: [Java on flowhawk.dev](https://flowhawk.dev/docs/languages#java), and [OpenTelemetry for Spring Boot](https://flowhawk.dev/integrations/opentelemetry-spring-boot).
