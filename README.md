# Flowhawk examples

Small apps that send traces, logs and errors to [Flowhawk](https://flowhawk.dev). Each one is the same little shop: a product list, a checkout, and a declined card on every fifth checkout so an error shows up in Issues. Pick the language you use, run it for a minute, and you have real data in Flowhawk to look at.

| Example | What it uses | Guide |
| --- | --- | --- |
| [node](node) | `@flowhawk/sdk-node` with Express | [Node.js](https://flowhawk.dev/docs/languages#node) |
| [python](python) | `flowhawk-sdk` with Flask | [Python](https://flowhawk.dev/docs/languages#python) |
| [go](go) | `flowhawk-go` with `net/http` | [Go](https://flowhawk.dev/docs/languages#go) |
| [java](java) | The OpenTelemetry Java agent with the Flowhawk extension, Spring Boot | [Java](https://flowhawk.dev/docs/languages#java) |
| [rust](rust) | The `flowhawk` crate with axum | [Rust](https://flowhawk.dev/docs/languages#rust) |
| [browser](browser) | `@flowhawk/browser` on a Vite page that calls one of the backends | [Browser](https://flowhawk.dev/docs/languages#browser-mobile) |
| [opentelemetry/ruby](opentelemetry/ruby) | Plain OpenTelemetry with Sinatra | [Ruby](https://flowhawk.dev/docs/languages#ruby) |
| [opentelemetry/dotnet](opentelemetry/dotnet) | Plain OpenTelemetry with ASP.NET Core | [.NET](https://flowhawk.dev/docs/languages#dotnet) |

The Flowhawk SDKs tag each request with its business flow and take sampling settings from Flowhawk. The plain OpenTelemetry examples need nothing from us, and Flowhawk matches their requests to flows on its side.

## Before you start

You need a Flowhawk workspace. [Start a free trial](https://app.flowhawk.dev/signup?trial=1) if you don't have one. Then create a key in **Settings > API keys** and pick **Services** (the browser example needs a **Web pages** key instead).

Set these in your shell. The key stays out of the code, as it should in your own apps.

```sh
export FLOWHAWK_API_KEY=<your Services key>
export FLOWHAWK_CONTROL_URL=https://api.flowhawk.dev
export OTEL_EXPORTER_OTLP_ENDPOINT=https://ingest.flowhawk.dev
export FLOWHAWK_ENVIRONMENT=production
```

`FLOWHAWK_ENVIRONMENT=production` matters because flow health and flow alerts count production traffic only. Set `FLOWHAWK_SERVICE_VERSION` too if you want to see the run as a deploy. The plain OpenTelemetry examples use the standard `OTEL_` variables instead, listed in their README.

## Run one

Every backend listens on port 8080. Start one as its README says, then send it some traffic from another terminal:

```sh
./traffic.sh                 # 20 rounds against http://localhost:8080
./traffic.sh http://localhost:8080 100
```

Open **Setup** in Flowhawk. The service shows up within a minute (`shop-node`, `shop-python` and so on). Once traffic arrives, Setup drafts a map of your flows from the routes it saw. Accept it, and `POST /checkout` becomes a checkout flow with its own health and alerts, and the declined cards show up in Issues.

## After a deploy

The [deploy check Action](https://flowhawk.dev/integrations/deploy-check-github-action) waits for Flowhawk's verdict on a deploy and fails the job when it made a flow worse. Any of these examples works with it once it runs somewhere with a version set.

## Licence

Apache 2.0. Copy what you need.
