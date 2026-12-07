# Go example

A `net/http` shop that sends traces, logs and errors to Flowhawk with [`flowhawk-go`](https://github.com/flowhawk-dev/flowhawk-go). Go 1.26 or later.

`flowhawk.Middleware` names each request after its route, `flowhawk.Logger()` sends `log/slog` records with their request, and `flowhawk.RecordError` puts a declined card in Issues. On Ctrl-C or SIGTERM the server stops and the SDK flushes what it holds.

## Run it

Set `FLOWHAWK_API_KEY`, `FLOWHAWK_CONTROL_URL`, `OTEL_EXPORTER_OTLP_ENDPOINT` and `FLOWHAWK_ENVIRONMENT` as the [main README](../README.md#before-you-start) says, then:

```sh
go run .
```

In another terminal, `../traffic.sh` sends a few minutes of requests. The service shows up in Flowhawk as `shop-go`.

Guide: [Go on flowhawk.dev](https://flowhawk.dev/docs/languages#go). For plain OpenTelemetry, see [OpenTelemetry for Go](https://flowhawk.dev/integrations/opentelemetry-go).
