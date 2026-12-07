import logging
import os
import signal
import sys
import time

import flowhawk_sdk

# Start the SDK once, before Flask is imported, so it can instrument it.
flowhawk_sdk.init(service="shop-python")

from flask import Flask, jsonify, request  # noqa: E402

logging.basicConfig(level=logging.INFO)
log = logging.getLogger("shop")
app = Flask(__name__)

PRODUCTS = [
    {"id": "p1", "name": "Coffee beans", "price": 14},
    {"id": "p2", "name": "Grinder", "price": 89},
    {"id": "p3", "name": "Filter papers", "price": 4},
]


@app.get("/products")
def products():
    log.info("listed %d products", len(PRODUCTS))
    return jsonify(PRODUCTS)


@app.post("/checkout")
def checkout():
    log.info("checkout started")
    if request.args.get("card") == "declined":
        log.warning("payment refused by the card issuer")
        # An unhandled error is recorded on the request and shows up in Issues.
        raise RuntimeError("card declined")
    return jsonify(order=f"ord_{int(time.time() * 1000)}")


@app.get("/health")
def health():
    return "ok"


def stop(*_):
    # sys.exit runs the SDK's exit hook, which flushes what is buffered.
    sys.exit(0)


signal.signal(signal.SIGTERM, stop)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", "8080")))
