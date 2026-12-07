# Rust example

An axum shop that sends traces, logs and errors to Flowhawk with the [`flowhawk`](https://crates.io/crates/flowhawk) crate. Rust 1.85 or later.

`telemetry.tracing_layer()` turns `tracing` spans and events into traces and logs. tower-http's `TraceLayer` starts one server span per request with `flowhawk::request_span`, named by its route, and `flowhawk::record_status` marks a 500 as failed. An error passed to `tracing::error!` shows up in Issues.

## Run it

Set `FLOWHAWK_API_KEY`, `FLOWHAWK_CONTROL_URL`, `OTEL_EXPORTER_OTLP_ENDPOINT` and `FLOWHAWK_ENVIRONMENT` as the [main README](../README.md#before-you-start) says, then:

```sh
cargo run --release
```

In another terminal, `../traffic.sh` sends a few minutes of requests. The service shows up in Flowhawk as `shop-rust`.

Guide: [Rust on flowhawk.dev](https://flowhawk.dev/docs/languages#rust), and [OpenTelemetry for Rust](https://flowhawk.dev/integrations/opentelemetry-rust).
