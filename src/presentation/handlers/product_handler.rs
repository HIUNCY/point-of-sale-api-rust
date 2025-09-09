use axum::{response::IntoResponse, extract::State, Json};
use std::sync::Arc;
use validator::Validate;
use axum::extract::Path;
use crate::application::{
    dto::product_dto::CreateProductDto,
    dto::product_dto::UpdateProductDto,
    mappers::product_mapper::{to_product_dto_list, to_product_dto, to_low_stock_dto_list},
};
use crate::domain::repositories::product_repository::ProductRepository;
use crate::shared::errors::AppError;
use crate::presentation::responses::ApiResponse;

pub async fn get_all_products<T: ProductRepository>(
    State(repository): State<Arc<T>>,
) -> Result<impl IntoResponse, AppError> {
    let products = repository.find_all().await?;
    let product_dtos = to_product_dto_list(&products);
    Ok(ApiResponse::new(product_dtos, "Daftar produk berhasil diambil"))
}

pub async fn create_product<T: ProductRepository>(
    State(repository): State<Arc<T>>,
    Json(payload): Json<CreateProductDto>,
) -> Result<impl IntoResponse, AppError> {
    payload.validate()?;

    let product = repository.create(&payload).await?;
    let product_dto = to_product_dto(&product);

    Ok(ApiResponse::new_created(product_dto, "Produk berhasil dibuat"))
}

pub async fn update_product<T: ProductRepository>(
    State(repository): State<Arc<T>>,
    Path(id): Path<i32>,
    Json(payload): Json<UpdateProductDto>,
) -> Result<impl IntoResponse, AppError> {
    payload.validate()?;

    let product = repository.update(id, &payload).await?;
    let product_dto = to_product_dto(&product);

    Ok(ApiResponse::new(product_dto, "Produk berhasil dirubah"))

}

pub async fn get_product_by_id<T: ProductRepository>(
    State(repository): State<Arc<T>>,
    Path(id): Path<i32>,
) -> Result<impl IntoResponse, AppError> {
    let product = repository.find_by_id(id).await?;

    let product_dto = to_product_dto(&product);

    Ok(ApiResponse::new(product_dto, "Produk berhasil ditemukan"))
}

pub async fn delete_product<T: ProductRepository>(
    State(repository): State<Arc<T>>,
    Path(id): Path<i32>,
) -> Result<impl IntoResponse, AppError> {
    repository.delete(id).await?;

    Ok(ApiResponse::new(serde_json::json!({}), "Produk berhasil dihapus"))
}

pub async fn get_low_stock_products<T: ProductRepository>(
    State(repository): State<Arc<T>>,
) -> Result<impl IntoResponse, AppError> {
    let products = repository.find_low_stock().await?;
    let low_stock_dtos = to_low_stock_dto_list(&products);

    Ok(ApiResponse::new(low_stock_dtos, "Daftar produk stok menipis berhasil diambil"))
}

pub async fn get_all_categories<T: ProductRepository>(
    State(repository): State<Arc<T>>,
) -> Result<impl IntoResponse, AppError> {
    let categories = repository.find_all_categories().await?;

    Ok(ApiResponse::new(categories, "Daftar kategori berhasil diambil"))
}
