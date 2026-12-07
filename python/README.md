# Python example

A Flask shop that sends traces, logs and errors to Flowhawk with [`flowhawk-sdk`](https://pypi.org/project/flowhawk-sdk/). Python 3.10 or later.

`flowhawk_sdk.init()` runs before Flask is imported, so Flask is instrumented. Records from the `logging` module go out as logs, tied to their request, and an unhandled error shows up in Issues.

## Run it

Set `FLOWHAWK_API_KEY`, `FLOWHAWK_CONTROL_URL`, `OTEL_EXPORTER_OTLP_ENDPOINT` and `FLOWHAWK_ENVIRONMENT` as the [main README](../README.md#before-you-start) says, then:

```sh
python3 -m venv .venv
. .venv/bin/activate
pip install -r requirements.txt
python app.py
```

In another terminal, `../traffic.sh` sends a few minutes of requests. The service shows up in Flowhawk as `shop-python`.

Guide: [Python on flowhawk.dev](https://flowhawk.dev/docs/languages#python). For plain OpenTelemetry with Flask, see [OpenTelemetry for Flask](https://flowhawk.dev/integrations/opentelemetry-flask).
