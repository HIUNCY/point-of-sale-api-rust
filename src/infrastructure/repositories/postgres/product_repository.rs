use async_trait::async_trait;
use sqlx::PgPool;
use std::sync::Arc;
use crate::domain::{
    entities::Product,
    repositories::{product_repository::{ProductRepository}},
};
use crate::application::dto::product_dto::{CreateProductDto, UpdateProductDto};
use crate::shared::errors::AppError;

pub struct PostgresProductRepository {
    pool: Arc<PgPool>,
}

impl PostgresProductRepository {
    pub fn new(pool: Arc<PgPool>) -> Self {
        Self { pool }
    }
}

#[async_trait]
impl ProductRepository for PostgresProductRepository {
    async fn find_all(&self) -> Result<Vec<Product>, AppError> {
        let products = sqlx::query_as!(
            Product,
            "SELECT id, name, category, price, unit, stock, min_stock, purchase_price, is_active, created_at, updated_at FROM products WHERE is_active = TRUE ORDER BY name"
        )
        .fetch_all(&*self.pool)
        .await?;

        Ok(products)
    }

    async fn create(&self, data: &CreateProductDto) -> Result<Product, AppError> {
        let product = sqlx::query_as!(
            Product,
            r#"
            INSERT INTO products (name, category, price, unit, stock, min_stock)
            VALUES ($1, $2, $3, $4, $5, $6)
            RETURNING id, name, category, price, unit, stock, min_stock, purchase_price, is_active, created_at, updated_at
            "#,
            data.name,
            data.category,
            data.price,
            data.unit,
            &data.stock,
            &data.min_stock
        )
        .fetch_one(&*self.pool)
        .await?;

        Ok(product)
    }

    async fn find_by_id(&self, id: i32) -> Result<Product, AppError> {
        let product = sqlx::query_as!(
            Product,
            r#"
            SELECT id, name, category, price, unit, stock, min_stock, purchase_price, is_active, created_at, updated_at
            FROM products
            WHERE id = $1
            "#,
            id
        )
        .fetch_optional(&*self.pool)
        .await?;

        match product {
            Some(p) => Ok(p),
            None => Err(AppError::NotFound(format!("Product with ID {} not found", id))),
        }
    }

    async fn update(&self, id: i32, data: &UpdateProductDto) -> Result<Product, AppError> {
        let mut current_product = self.find_by_id(id).await?;

        if let Some(name) = &data.name {
            current_product.name = name.clone();
        }
        if let Some(price) = data.price {
            current_product.price = price;
        }
        if let Some(stock) = &data.stock {
            current_product.stock = stock.clone();
        }
        if let Some(min_stock) = &data.min_stock {
            current_product.min_stock = min_stock.clone();
        }
        if let Some(category) = &data.category {
            current_product.category = category.clone();
        }
        if let Some(unit) = &data.unit {
            current_product.unit = unit.clone();
        }

        let updated_product = sqlx::query_as!(
            Product,
            r#"
            UPDATE products
            SET name = $1, category = $2, price = $3, unit = $4, stock = $5, min_stock = $6, updated_at = NOW()
            WHERE id = $7
            RETURNING id, name, category, price, unit, stock, min_stock, purchase_price, is_active, created_at, updated_at
            "#,
            current_product.name,
            current_product.category,
            current_product.price,
            current_product.unit,
            current_product.stock,
            current_product.min_stock,
            id
        )
        .fetch_one(&*self.pool)
        .await?;

        Ok(updated_product)
    }

    async fn delete(&self, id: i32) -> Result<(), AppError> {
        let result = sqlx::query!(
            "DELETE FROM products WHERE id = $1",
            id
        )
        .execute(&*self.pool)
        .await?;

        if result.rows_affected() == 0 {
            return Err(AppError::NotFound(format!("Product with ID {} not found", id)));
        }

        Ok(())
    }

    async fn find_low_stock(&self) -> Result<Vec<Product>, AppError> {
        let products = sqlx::query_as!(
            Product,
            r#"
            SELECT id, name, category, price, unit, stock, min_stock, purchase_price, is_active, created_at, updated_at
            FROM products
            WHERE stock <= min_stock AND is_active = TRUE
            ORDER BY (stock - min_stock) ASC
            "#
        )
        .fetch_all(&*self.pool)
        .await?;

        Ok(products)
    }

    async fn find_all_categories(&self) -> Result<Vec<String>, AppError> {
        let categories = sqlx::query_scalar(
            "SELECT DISTINCT category FROM products ORDER BY category ASC"
        )
        .fetch_all(&*self.pool)
        .await?;

        Ok(categories)
    }
}
