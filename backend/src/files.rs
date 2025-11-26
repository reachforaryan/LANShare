use axum::{
    extract::Path,
    http::{header, StatusCode},
    response::{IntoResponse, Json},
    body::Body,
};
use serde::Serialize;
use tokio::fs;
use tokio_util::io::ReaderStream;

#[derive(Serialize)]
pub struct FileInfo {
    pub filename: String,
    pub size: u64,
}

pub async fn list_files_handler() -> impl IntoResponse {
    let mut files = Vec::new();
    let mut entries = match fs::read_dir("uploads").await {
        Ok(entries) => entries,
        Err(_) => return Json(Vec::<FileInfo>::new()).into_response(), // Return empty list if dir doesn't exist
    };

    while let Ok(Some(entry)) = entries.next_entry().await {
        if let Ok(metadata) = entry.metadata().await {
            if metadata.is_file() {
                if let Ok(filename) = entry.file_name().into_string() {
                    files.push(FileInfo {
                        filename,
                        size: metadata.len(),
                    });
                }
            }
        }
    }

    Json(files).into_response()
}

pub async fn download_file_handler(Path(filename): Path<String>) -> impl IntoResponse {
    let safe_filename = sanitize_filename::sanitize(&filename);
    let filepath = format!("uploads/{}", safe_filename);

    let file = match fs::File::open(&filepath).await {
        Ok(file) => file,
        Err(_) => return (StatusCode::NOT_FOUND, "File not found").into_response(),
    };

    let stream = ReaderStream::new(file);
    let body = Body::from_stream(stream);

    let headers = [
        (header::CONTENT_TYPE, "application/octet-stream"),
        (
            header::CONTENT_DISPOSITION,
            &format!("attachment; filename=\"{}\"", safe_filename),
        ),
    ];

    (headers, body).into_response()
}
