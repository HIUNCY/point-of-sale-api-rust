use chrono::{DateTime, Utc};
use bigdecimal::BigDecimal;

#[derive(Debug, sqlx::FromRow)]
#[derive(serde::Serialize)]
pub struct Product {
    pub id: i32,
    pub name: String,
    pub category: String,
    pub price: i32,
    pub unit: String,
    pub stock: BigDecimal,
    pub min_stock: BigDecimal,
    pub purchase_price: Option<i32>,
    pub is_active: bool,
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}
