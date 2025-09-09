use crate::application::dto::product_dto::{ProductDto, LowStockProductDto};
use crate::domain::entities::Product;

pub fn to_product_dto(product: &Product) -> ProductDto {
    ProductDto {
        id: product.id,
        name: product.name.clone(),
        category: product.category.clone(),
        price: product.price,
        unit: product.unit.clone(),
        stock: product.stock.to_string(),
        min_stock: product.min_stock.to_string(),
        created_at: product.created_at.to_rfc3339(),
        updated_at: product.updated_at.to_rfc3339(),
    }
}

pub fn to_product_dto_list(products: &[Product]) -> Vec<ProductDto> {
    products.iter().map(to_product_dto).collect()
}

pub fn to_low_stock_dto_list(products: &[Product]) -> Vec<LowStockProductDto> {
    products
        .iter()
        .map(|p| {
            let difference = &p.stock - &p.min_stock;
            LowStockProductDto {
                id: p.id,
                name: p.name.clone(),
                current_stock: p.stock.to_string(),
                min_stock: p.min_stock.to_string(),
                difference: difference.to_string(),
            }
        })
        .collect()
}
