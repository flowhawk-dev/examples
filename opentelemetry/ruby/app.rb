# A small Sinatra shop that sends traces, logs and errors to Flowhawk with plain OpenTelemetry.
# Configure OpenTelemetry after the framework is loaded, or nothing is instrumented.
require "sinatra"
require "json"
require "logger"
require "opentelemetry/sdk"
require "opentelemetry/exporter/otlp"
require "opentelemetry-logs-sdk"
require "opentelemetry/exporter/otlp_logs"
require "opentelemetry/instrumentation/all"
require "opentelemetry-instrumentation-logger"

# Reads OTEL_SERVICE_NAME, OTEL_EXPORTER_OTLP_ENDPOINT, OTEL_EXPORTER_OTLP_HEADERS and
# OTEL_RESOURCE_ATTRIBUTES from the environment (see the README).
OpenTelemetry::SDK.configure do |c|
  c.use_all("OpenTelemetry::Instrumentation::Logger" => { enabled: true })
end

# Lines written through Ruby's Logger also go out as logs, with the request's trace.
LOG = Logger.new($stdout)

set :port, Integer(ENV.fetch("PORT", "8080"))
set :bind, "0.0.0.0"
set :show_exceptions, false
set :raise_errors, false

PRODUCTS = [
  { id: "p1", name: "Coffee beans", price: 14 },
  { id: "p2", name: "Grinder", price: 89 },
  { id: "p3", name: "Filter papers", price: 4 },
].freeze

get "/products" do
  LOG.info("listed #{PRODUCTS.size} products")
  content_type :json
  PRODUCTS.to_json
end

post "/checkout" do
  LOG.info("checkout started")
  if params["card"] == "declined"
    LOG.warn("payment refused by the card issuer")
    raise "card declined"
  end
  content_type :json
  { order: "ord_#{(Time.now.to_f * 1000).to_i}" }.to_json
end

get "/health" do
  "ok"
end

# The error goes on the request span with its stack, so it shows up in Issues.
error do
  err = env["sinatra.error"]
  span = OpenTelemetry::Trace.current_span
  span.record_exception(err)
  span.status = OpenTelemetry::Trace::Status.error(err.message)
  status 500
  content_type :json
  { error: err.message }.to_json
end

# Flush what is buffered when the server stops. (Not at_exit: Sinatra starts its server in an at_exit hook,
# and a hook added later runs first.)
on_stop do
  OpenTelemetry.tracer_provider.shutdown
  OpenTelemetry.logger_provider.shutdown
end
