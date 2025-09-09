use crate::{
    infrastructure::repositories::postgres::product_repository::PostgresProductRepository, presentation::handlers::product_handler
};
use axum::{
    routing::{get, put},
    Router,
};
use std::sync::Arc;

pub fn create_product_router(state: Arc<PostgresProductRepository>) -> Router {
    Router::new()
        .route(
            "/",
            get(product_handler::get_all_products::<PostgresProductRepository>)
                .post(product_handler::create_product::<PostgresProductRepository>),
        )
        .route(
            "/low-stock",
            get(product_handler::get_low_stock_products::<PostgresProductRepository>),
        )
        .route(
            "/categories",
            get(product_handler::get_all_categories::<PostgresProductRepository>),
        )
        .route(
            "/{id}",
            put(product_handler::update_product::<PostgresProductRepository>)
            .get(product_handler::get_product_by_id::<PostgresProductRepository>)
            .delete(product_handler::delete_product::<PostgresProductRepository>),
        )
        .with_state(state)
}
