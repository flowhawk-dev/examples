# Ruby example (plain OpenTelemetry)

A Sinatra shop that sends traces, logs and errors to Flowhawk with the OpenTelemetry Ruby SDK. Ruby 3.1 or later.

OpenTelemetry is configured after Sinatra is required, because configured earlier it instruments nothing. `use_all` turns on the Rack, Sinatra and Net::HTTP instrumentation, and the Logger instrumentation sends lines written with Ruby's `Logger` as logs. The error handler records the exception on the request span, so a declined card shows up in Issues.

## Run it

Set the `OTEL_` variables from the [OpenTelemetry README](../README.md), then:

```sh
bundle install
OTEL_SERVICE_NAME=shop-ruby bundle exec ruby app.rb
```

In another terminal, `../../traffic.sh` sends a few minutes of requests. The service shows up in Flowhawk as `shop-ruby`.

Guide: [Ruby on flowhawk.dev](https://flowhawk.dev/docs/languages#ruby), and [OpenTelemetry for Rails](https://flowhawk.dev/integrations/opentelemetry-rails) for a Rails app.
