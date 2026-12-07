# .NET example (plain OpenTelemetry)

An ASP.NET Core minimal API that sends traces, metrics, logs and errors to Flowhawk with OpenTelemetry for .NET. .NET 10.

`Program.cs` adds the ASP.NET Core and HttpClient instrumentation and the OTLP exporter for traces, metrics and `ILogger` logs. `RecordException` keeps an unhandled exception on its request span, so a declined card shows up in Issues.

## Run it

Set the `OTEL_` variables from the [OpenTelemetry README](../README.md), then:

```sh
OTEL_SERVICE_NAME=shop-dotnet dotnet run
```

In another terminal, `../../traffic.sh` sends a few minutes of requests. The service shows up in Flowhawk as `shop-dotnet`.

Guide: [OpenTelemetry for .NET](https://flowhawk.dev/integrations/opentelemetry-dotnet).
