use axum::{http::StatusCode, Json};
use serde::Serialize;

#[derive(Serialize)]
pub struct ApiResponse<T: Serialize> {
    success: bool,
    message: String,
    data: T,
}

impl<T: Serialize> ApiResponse<T> {
    pub fn new(data: T, message: &str) -> (StatusCode, Json<Self>) {
        let response = Self {
            success: true,
            message: message.to_string(),
            data,
        };
        (StatusCode::OK, Json(response))
    }

    pub fn new_created(data: T, message: &str) -> (StatusCode, Json<Self>) {
        let response = Self {
            success: true,
            message: message.to_string(),
            data,
        };
        (StatusCode::CREATED, Json(response))
    }
}
