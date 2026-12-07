#!/bin/sh
# Builds the app, fetches the OpenTelemetry Java agent and the Flowhawk extension once, and starts the shop.
set -e
cd "$(dirname "$0")"
mkdir -p agent
[ -f agent/opentelemetry-javaagent.jar ] || curl -fsSL -o agent/opentelemetry-javaagent.jar \
  https://github.com/open-telemetry/opentelemetry-java-instrumentation/releases/latest/download/opentelemetry-javaagent.jar
[ -f agent/flowhawk-sdk.jar ] || curl -fsSL -o agent/flowhawk-sdk.jar \
  https://repo1.maven.org/maven2/dev/flowhawk/flowhawk-sdk/0.1.0/flowhawk-sdk-0.1.0.jar
[ -f target/shop-java.jar ] || mvn -q -DskipTests package

export OTEL_SERVICE_NAME="${OTEL_SERVICE_NAME:-shop-java}"
exec java -javaagent:agent/opentelemetry-javaagent.jar \
  -Dotel.javaagent.extensions=agent/flowhawk-sdk.jar \
  -jar target/shop-java.jar
