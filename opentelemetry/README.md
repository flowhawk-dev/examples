# Plain OpenTelemetry examples

These use only the OpenTelemetry SDK of their language, configured with the standard environment variables. Flowhawk needs nothing else: it matches requests to your flows on its side by service and route.

Set these instead of the `FLOWHAWK_` variables. The space in the header is written `%20`.

```sh
export OTEL_EXPORTER_OTLP_ENDPOINT=https://ingest.flowhawk.dev
export OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf
export OTEL_EXPORTER_OTLP_HEADERS="Authorization=Bearer%20<your Services key>"
export OTEL_RESOURCE_ATTRIBUTES="deployment.environment=production,service.version=1.0.0"
```

Each example sets its own `OTEL_SERVICE_NAME` in its README.

| Example | Framework |
| --- | --- |
| [ruby](ruby) | Sinatra |
| [dotnet](dotnet) | ASP.NET Core |

The same settings work for any language: see [the same settings everywhere](https://flowhawk.dev/docs/languages#settings) and the [integration guides](https://flowhawk.dev/integrations/).
