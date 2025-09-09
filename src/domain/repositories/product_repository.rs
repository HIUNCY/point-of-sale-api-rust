use async_trait::async_trait;
use crate::domain::entities::Product;
use crate::application::dto::product_dto::{CreateProductDto, UpdateProductDto};
use crate::shared::errors::AppError;

#[async_trait]
pub trait ProductRepository: Send + Sync {
    async fn find_all(&self) -> Result<Vec<Product>, AppError>;
    async fn create(&self, data: &CreateProductDto) -> Result<Product, AppError>;
    async fn find_by_id(&self, id: i32) -> Result<Product, AppError>;
    async fn update(&self, id: i32, data: &UpdateProductDto) -> Result<Product, AppError>;
    async fn delete(&self, id: i32) -> Result<(), AppError>;
    async fn find_low_stock(&self) -> Result<Vec<Product>, AppError>;
    async fn find_all_categories(&self) -> Result<Vec<String>, AppError>;
}
