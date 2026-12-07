# Node.js example

An Express shop that sends traces, logs and errors to Flowhawk with [`@flowhawk/sdk-node`](https://www.npmjs.com/package/@flowhawk/sdk-node). Node.js 18 or later.

The SDK starts on the first line of `app.js`, before Express is loaded, so it can instrument it. Lines written with `console` go out as logs, tied to their request. The error handler passes errors to `recordError`, so a declined card shows up in Issues.

## Run it

Set `FLOWHAWK_API_KEY`, `FLOWHAWK_CONTROL_URL`, `OTEL_EXPORTER_OTLP_ENDPOINT` and `FLOWHAWK_ENVIRONMENT` as the [main README](../README.md#before-you-start) says, then:

```sh
npm install
npm start
```

In another terminal, `../traffic.sh` sends a few minutes of requests. The service shows up in Flowhawk as `shop-node`.

Guide: [Node.js on flowhawk.dev](https://flowhawk.dev/docs/languages#node). For plain OpenTelemetry with Express, see [OpenTelemetry for Express](https://flowhawk.dev/integrations/opentelemetry-express).
