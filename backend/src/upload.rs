use axum::{
    extract::Multipart,
    http::StatusCode,
    response::{IntoResponse, Json},
};
use serde::Serialize;
use tokio::fs;
use uuid::Uuid;

#[derive(Serialize)]
pub struct FileMetadata {
    pub id: String,
    pub filename: String,
    pub size: u64,
}

use axum::extract::State;
use std::sync::Arc;
use crate::ws::AppState;

pub async fn upload_handler(
    State(state): State<Arc<AppState>>,
    mut multipart: Multipart,
) -> impl IntoResponse {
    let mut uploaded_files = Vec::new();

    while let Some(field) = multipart.next_field().await.unwrap_or(None) {
        let filename = if let Some(name) = field.file_name() {
            name.to_string()
        } else {
            continue;
        };

        let id = Uuid::new_v4().to_string();
        let safe_filename = sanitize_filename::sanitize(&filename);
        let filepath = format!("uploads/{}", safe_filename);
        
        // Ensure uploads directory exists (redundant if done in main, but safe)
        if let Err(_) = fs::create_dir_all("uploads").await {
            return (StatusCode::INTERNAL_SERVER_ERROR, "Failed to create uploads directory").into_response();
        }

        let data = match field.bytes().await {
            Ok(data) => data,
            Err(_) => return (StatusCode::BAD_REQUEST, "Failed to read file data").into_response(),
        };

        let size = data.len() as u64;

        if let Err(_) = fs::write(&filepath, &data).await {
             return (StatusCode::INTERNAL_SERVER_ERROR, "Failed to save file").into_response();
        }

        uploaded_files.push(FileMetadata {
            id,
            filename: safe_filename,
            size,
        });
    }

    if uploaded_files.is_empty() {
        return (StatusCode::BAD_REQUEST, "No files uploaded").into_response();
    }

    // Broadcast event
    // We could send the whole file list, but for now just a simple notification
    let _ = state.tx.send("file_added".to_string());

    Json(uploaded_files).into_response()
}
