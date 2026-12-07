#!/bin/sh
# Sends a little traffic to an example app: product lists, checkouts, and a
# declined card every fifth checkout so an error shows up in Issues.
# Usage: ./traffic.sh [base URL] [rounds]
base="${1:-http://localhost:8080}"
rounds="${2:-20}"
i=1
while [ "$i" -le "$rounds" ]; do
  curl -s -o /dev/null -w "GET  /products  %{http_code}\n" "$base/products"
  if [ $((i % 5)) -eq 0 ]; then
    curl -s -o /dev/null -w "POST /checkout  %{http_code} (declined card)\n" -X POST "$base/checkout?card=declined"
  else
    curl -s -o /dev/null -w "POST /checkout  %{http_code}\n" -X POST "$base/checkout"
  fi
  i=$((i + 1))
  sleep 0.5
done
