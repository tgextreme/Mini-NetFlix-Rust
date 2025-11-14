use std::env;

/// Configuración de la aplicación cargada desde variables de entorno
#[derive(Debug, Clone)]
pub struct Config {
    pub host: String,
    pub port: u16,
    pub database_url: String,
    pub jwt_secret: String,
    pub jwt_expiration_hours: i64,
}

impl Config {
    /// Carga la configuración desde variables de entorno
    /// Retorna error si falta alguna variable requerida
    pub fn from_env() -> Result<Self, anyhow::Error> {
        dotenvy::dotenv().ok(); // Intenta cargar .env, no es crítico si falla

        Ok(Config {
            host: env::var("HOST").unwrap_or_else(|_| "127.0.0.1".to_string()),
            port: env::var("PORT")
                .unwrap_or_else(|_| "3000".to_string())
                .parse()?,
            database_url: env::var("DATABASE_URL")
                .expect("DATABASE_URL debe estar definida"),
            jwt_secret: env::var("JWT_SECRET")
                .expect("JWT_SECRET debe estar definida"),
            jwt_expiration_hours: env::var("JWT_EXPIRATION_HOURS")
                .unwrap_or_else(|_| "24".to_string())
                .parse()?,
        })
    }
}
