mod app;
mod config;
mod domain;
mod infra;
mod routes;

use config::Config;
use tracing_subscriber::{layer::SubscriberExt, util::SubscriberInitExt};

#[tokio::main]
async fn main() -> Result<(), anyhow::Error> {
    // Inicializar sistema de logging
    tracing_subscriber::registry()
        .with(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| "rustflix_backend=debug,tower_http=debug".into()),
        )
        .with(tracing_subscriber::fmt::layer())
        .init();

    // Cargar configuración
    let config = Config::from_env()?;
    tracing::info!("Configuración cargada correctamente");

    // Crear aplicación
    let app = app::create_app(config.clone()).await?;

    // Iniciar servidor
    let addr = format!("{}:{}", config.host, config.port);
    let listener = tokio::net::TcpListener::bind(&addr).await?;
    
    tracing::info!("🚀 Servidor escuchando en http://{}", addr);
    tracing::info!("📡 Health check disponible en http://{}/health", addr);

    axum::serve(listener, app).await?;

    Ok(())
}
