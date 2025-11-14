use crate::{config::Config, infra::db, routes};
use axum::Router;
use sqlx::PgPool;
use tower_http::{
    cors::{Any, CorsLayer},
    trace::TraceLayer,
};

/// Estado compartido de la aplicación
#[derive(Clone)]
pub struct AppState {
    pub pool: PgPool,
    pub config: Config,
}

/// Crea y configura la aplicación completa
pub async fn create_app(config: Config) -> Result<Router, anyhow::Error> {
    // Conectar a la base de datos
    let pool = db::create_pool(&config.database_url).await?;

    // Ejecutar migraciones
    db::run_migrations(&pool).await?;

    // Crear estado compartido
    let state = AppState {
        pool,
        config,
    };

    // Configurar CORS (permitir cualquier origen en desarrollo)
    let cors = CorsLayer::new()
        .allow_origin(Any)
        .allow_methods(Any)
        .allow_headers(Any);

    // Crear router con todas las rutas
    let app = routes::create_router(state)
        .layer(cors)
        .layer(TraceLayer::new_for_http());

    Ok(app)
}
