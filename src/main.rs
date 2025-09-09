mod domain;
mod infrastructure;
mod presentation;
mod application;
mod config;
mod shared;


use axum::{routing::get, Json, Router};
use sqlx::postgres::PgPoolOptions;
use std::net::SocketAddr;
use std::sync::Arc;
use tokio;
use tracing::info;
use tracing_subscriber::{layer::SubscriberExt, util::SubscriberInitExt};
use crate::infrastructure::repositories::postgres::product_repository::PostgresProductRepository;
use crate::presentation::{
    routes::product_routes::create_product_router,
};

#[tokio::main]
async fn main() {
    tracing_subscriber::registry()
        .with(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| "pos_warung_api=debug,tower_http=debug".into()),
        )
        .with(tracing_subscriber::fmt::layer())
        .init();

    info!("🚀 Starting POS Warung API server...");

    let config = config::app_config::AppConfig::load();

    let pool = match PgPoolOptions::new()
        .max_connections(10)
        .connect(&config.database_url)
        .await
    {
        Ok(pool) => {
            info!("✅ Database connection successful");
            pool
        }
        Err(err) => {
            tracing::error!("❌ Failed to connect to the database: {:?}", err);
            std::process::exit(1);
        }
    };

    let app_state = Arc::new(PostgresProductRepository::new(Arc::new(pool)));

    let product_router = create_product_router(app_state);

    let app = Router::new()
        .route("/health", get(health_check_handler))
        .nest("/v1/products", product_router);

    let addr: SocketAddr = config.server_address.parse().expect("Invalid server address format");
    let listener = tokio::net::TcpListener::bind(addr).await.unwrap();
    info!("🎧 Server listening on {}", listener.local_addr().unwrap());

    axum::serve(listener, app)
        .await
        .unwrap();
}

async fn health_check_handler() -> Json<serde_json::Value> {
    Json(serde_json::json!({
        "success": true,
        "message": "Server is healthy"
    }))
}
