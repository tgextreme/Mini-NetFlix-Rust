pub mod auth;

use crate::app::AppState;
use axum::{routing::{get, post}, Router};

/// Crea el router principal con todas las rutas de la aplicación
pub fn create_router(state: AppState) -> Router {
    Router::new()
        .route("/health", get(health_check))
        // Rutas de autenticación
        .route("/api/auth/register", post(auth::register))
        .route("/api/auth/login", post(auth::login))
        .route("/api/auth/me", get(auth::me))
        .with_state(state)
}

/// Endpoint de health check
async fn health_check() -> &'static str {
    "RustFlix backend is running! 🎬"
}
