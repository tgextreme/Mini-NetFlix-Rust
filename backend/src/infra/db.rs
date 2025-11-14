use sqlx::{postgres::PgPoolOptions, PgPool};

/// Crea y retorna un pool de conexiones a PostgreSQL
pub async fn create_pool(database_url: &str) -> Result<PgPool, sqlx::Error> {
    tracing::info!("Conectando a la base de datos...");

    let pool = PgPoolOptions::new()
        .max_connections(5)
        .connect(database_url)
        .await?;

    tracing::info!("✓ Conexión a la base de datos establecida");

    Ok(pool)
}

/// Ejecuta las migraciones pendientes
pub async fn run_migrations(pool: &PgPool) -> Result<(), sqlx::Error> {
    tracing::info!("Ejecutando migraciones...");
    sqlx::migrate!("./migrations").run(pool).await?;
    tracing::info!("✓ Migraciones ejecutadas correctamente");
    Ok(())
}
