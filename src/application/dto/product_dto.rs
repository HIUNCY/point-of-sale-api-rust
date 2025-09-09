use bigdecimal::BigDecimal;
use serde::{Deserialize, Serialize};
use validator::Validate;

#[derive(Deserialize, Validate)]
pub struct CreateProductDto {
    #[validate(length(min = 3, message = "Nama produk minimal 3 karakter"))]
    pub name: String,
    #[validate(length(min = 3, message = "Kategori minimal 3 karakter"))]
    pub category: String,
    #[validate(range(min = 0, message = "Harga harus positif"))]
    pub price: i32,
    #[validate(length(min = 1, message = "Satuan tidak boleh kosong"))]
    pub unit: String,
    pub stock: BigDecimal,
    pub min_stock: BigDecimal,
}

#[derive(Deserialize, Validate, Default)]
pub struct UpdateProductDto {
    #[validate(length(min = 3, message = "Nama produk minimal 3 karakter"))]
    pub name: Option<String>,
    #[validate(range(min = 0, message = "Harga harus positif"))]
    pub price: Option<i32>,
    pub stock: Option<BigDecimal>,
    pub min_stock: Option<BigDecimal>,
    pub category: Option<String>,
    pub unit: Option<String>,
}

#[derive(Serialize)]
pub struct ProductDto {
    pub id: i32,
    pub name: String,
    pub category: String,
    pub price: i32,
    pub unit: String,
    pub stock: String,
    pub min_stock: String,
    pub created_at: String,
    pub updated_at: String,
}

#[derive(Serialize)]
pub struct LowStockProductDto {
    pub id: i32,
    pub name: String,
    pub current_stock: String,
    pub min_stock: String,
    pub difference: String,
}
