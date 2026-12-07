//! A small shop that sends traces, logs and errors to Flowhawk with the Flowhawk Rust SDK.

use std::time::{Duration, SystemTime, UNIX_EPOCH};

use axum::{
    extract::{MatchedPath, Query},
    http::{Request, StatusCode},
    response::Json,
    routing::{get, post},
    Router,
};
use serde_json::{json, Value};
use tower_http::trace::TraceLayer;
use tracing_subscriber::prelude::*;

#[derive(Debug)]
struct CardDeclined;

impl std::fmt::Display for CardDeclined {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str("card declined")
    }
}

impl std::error::Error for CardDeclined {}

#[tokio::main]
async fn main() {
    // Reads FLOWHAWK_API_KEY and the addresses from the environment. Keep the value alive until the end.
    let telemetry = flowhawk::init(flowhawk::Options { service: "shop-rust".into(), ..Default::default() })
        .expect("start Flowhawk");

    // tracing spans become trace spans and tracing events become logs, tied to their request and flow.
    tracing_subscriber::registry()
        .with(telemetry.tracing_layer())
        .with(tracing_subscriber::fmt::layer())
        .init();

    let app = Router::new()
        .route("/products", get(products))
        .route("/checkout", post(checkout))
        .route("/health", get(|| async { "ok" }))
        .layer(
            TraceLayer::new_for_http()
                // One server span per request, named by its route (POST /checkout).
                .make_span_with(|req: &Request<_>| {
                    let route = req.extensions().get::<MatchedPath>().map(|p| p.as_str().to_owned());
                    flowhawk::request_span(req, route.as_deref())
                })
                .on_response(|res: &axum::response::Response, _: Duration, span: &tracing::Span| {
                    flowhawk::record_status(span, res.status().as_u16());
                }),
        );

    let port = std::env::var("PORT").unwrap_or_else(|_| "8080".into());
    let listener = tokio::net::TcpListener::bind(format!("0.0.0.0:{port}")).await.unwrap();
    tracing::info!("shop-rust listening on http://localhost:{port}");
    axum::serve(listener, app).with_graceful_shutdown(stop_signal()).await.unwrap();

    // Flush what is buffered before the process exits.
    telemetry.shutdown();
}

async fn products() -> Json<Value> {
    tracing::info!("listed 3 products");
    Json(json!([
        { "id": "p1", "name": "Coffee beans", "price": 14 },
        { "id": "p2", "name": "Grinder", "price": 89 },
        { "id": "p3", "name": "Filter papers", "price": 4 }
    ]))
}

async fn checkout(Query(q): Query<std::collections::HashMap<String, String>>) -> (StatusCode, Json<Value>) {
    tracing::info!("checkout started");
    if q.get("card").map(String::as_str) == Some("declined") {
        let err = CardDeclined;
        tracing::warn!("payment refused by the card issuer");
        // An error on a warn or error event is sent with its type and message, so it shows in Issues.
        tracing::error!(error = &err as &dyn std::error::Error, "checkout failed");
        return (StatusCode::INTERNAL_SERVER_ERROR, Json(json!({ "error": err.to_string() })));
    }
    let id = SystemTime::now().duration_since(UNIX_EPOCH).unwrap().as_millis();
    (StatusCode::OK, Json(json!({ "order": format!("ord_{id}") })))
}

async fn stop_signal() {
    let ctrl_c = tokio::signal::ctrl_c();
    #[cfg(unix)]
    {
        let mut term = tokio::signal::unix::signal(tokio::signal::unix::SignalKind::terminate()).unwrap();
        tokio::select! { _ = ctrl_c => {}, _ = term.recv() => {} }
    }
    #[cfg(not(unix))]
    ctrl_c.await.ok();
}
