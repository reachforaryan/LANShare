use axum::{
    routing::get_service,
    Router,
};
use std::net::SocketAddr;
use tower_http::services::{ServeDir, ServeFile};
use tracing_subscriber::{layer::SubscriberExt, util::SubscriberInitExt};

mod upload;
mod files;
mod ws;

use std::sync::Arc;
use tokio::sync::broadcast;

#[tokio::main]
async fn main() {
    // Initialize tracing
    tracing_subscriber::registry()
        .with(tracing_subscriber::EnvFilter::new(
            std::env::var("RUST_LOG").unwrap_or_else(|_| "backend=debug,tower_http=debug".into()),
        ))
        .with(tracing_subscriber::fmt::layer())
        .init();

    // Create a broadcast channel
    let (tx, _rx) = broadcast::channel(100);
    let app_state = Arc::new(ws::AppState { tx });

    // Serve static files from the "dist" directory
    let serve_dir = ServeDir::new("dist")
        .fallback(ServeFile::new("dist/index.html"));

    // Build our application with a route
    let app = Router::new()
        .route("/api/upload", axum::routing::post(upload::upload_handler))
        .route("/api/files", axum::routing::get(files::list_files_handler))
        .route("/api/files/{filename}", axum::routing::get(files::download_file_handler))
        .route("/ws", axum::routing::get(ws::ws_handler))
        .with_state(app_state)
        .layer(tower_http::limit::RequestBodyLimitLayer::new(10 * 1024 * 1024 * 1024)) // 10GB
        .fallback_service(get_service(serve_dir));

    // Run it
    let addr = SocketAddr::from(([0, 0, 0, 0], 8080));
    tracing::info!("listening on {}", addr);

    // Initialize mDNS
    let mdns = mdns_sd::ServiceDaemon::new().expect("Failed to create mDNS daemon");
    let service_type = "_lanshare._tcp.local.";
    let instance_name = "LANShare";
    let host_name = format!("{}.local.", instance_name);
    let port = 8080;
    let properties = [("version", "1.0")];

    let my_service = mdns_sd::ServiceInfo::new(
        service_type,
        instance_name,
        &host_name,
        "", // ip address (optional, daemon handles it)
        port,
        &properties[..],
    ).expect("Failed to create service info");

    mdns.register(my_service).expect("Failed to register mDNS service");
    tracing::info!("mDNS service registered: {} ({})", instance_name, service_type);
    
    let listener = tokio::net::TcpListener::bind(addr).await.unwrap();
    axum::serve(listener, app).await.unwrap();
}
