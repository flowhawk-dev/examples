// A small shop that sends traces, logs and errors to Flowhawk with plain OpenTelemetry for .NET.
// The exporter reads OTEL_EXPORTER_OTLP_ENDPOINT, OTEL_EXPORTER_OTLP_PROTOCOL, OTEL_EXPORTER_OTLP_HEADERS,
// OTEL_SERVICE_NAME and OTEL_RESOURCE_ATTRIBUTES from the environment (see the README).
using OpenTelemetry.Logs;
using OpenTelemetry.Metrics;
using OpenTelemetry.Trace;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddOpenTelemetry()
    .WithTracing(t => t
        // Unhandled exceptions go on the request span with their stack, so they show up in Issues.
        .AddAspNetCoreInstrumentation(o => o.RecordException = true)
        .AddHttpClientInstrumentation()
        .AddOtlpExporter())
    .WithMetrics(m => m.AddAspNetCoreInstrumentation().AddOtlpExporter());
builder.Logging.AddOpenTelemetry(l => l.AddOtlpExporter());

var app = builder.Build();
var log = app.Logger;

var products = new[]
{
    new Product("p1", "Coffee beans", 14),
    new Product("p2", "Grinder", 89),
    new Product("p3", "Filter papers", 4),
};

app.MapGet("/products", () =>
{
    log.LogInformation("listed {Count} products", products.Length);
    return products;
});

app.MapPost("/checkout", (string? card) =>
{
    log.LogInformation("checkout started");
    if (card == "declined")
    {
        log.LogWarning("payment refused by the card issuer");
        throw new InvalidOperationException("card declined");
    }
    return Results.Ok(new { order = $"ord_{DateTimeOffset.UtcNow.ToUnixTimeMilliseconds()}" });
});

app.MapGet("/health", () => "ok");

app.Run($"http://0.0.0.0:{Environment.GetEnvironmentVariable("PORT") ?? "8080"}");

record Product(string Id, string Name, int Price);
