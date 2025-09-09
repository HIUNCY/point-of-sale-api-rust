use axum::{
    http::StatusCode,
    response::{IntoResponse, Response},
    Json,
};
use serde_json::json;
use thiserror::Error;

#[derive(Error, Debug)]
pub enum AppError {
    #[error("Data tidak ditemukan: {0}")]
    NotFound(String),

    #[error("Input tidak valid: {0}")]
    ValidationError(#[from] validator::ValidationErrors),

    #[error("Terjadi kesalahan internal")]
    InternalServerError,

    // Ini untuk menangkap error dari `sqlx`
    #[error(transparent)]
    DatabaseError(#[from] sqlx::Error),
}

// Implementasi ini memungkinkan Axum mengubah AppError menjadi HTTP Response
impl IntoResponse for AppError {
    fn into_response(self) -> Response {
        let (status, error_message) = match self {
            AppError::NotFound(msg) => (StatusCode::NOT_FOUND, msg),
            AppError::ValidationError(err) => {
                let message = format!("Input tidak valid: {}", err).replace('\n', ", ");
                (StatusCode::BAD_REQUEST, message)
            }
            AppError::DatabaseError(_) | AppError::InternalServerError => (
                StatusCode::INTERNAL_SERVER_ERROR,
                "Terjadi kesalahan internal server".to_string(),
            ),
        };

        let body = Json(json!({
            "success": false,
            "message": error_message,
        }));

        (status, body).into_response()
    }
}
