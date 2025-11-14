use crate::app::AppState;
use crate::domain::{AuthResponse, LoginRequest, RegisterRequest, User, UserResponse};
use crate::infra::{AppError, AppResult};
use argon2::{
    password_hash::{rand_core::OsRng, PasswordHash, PasswordHasher, PasswordVerifier, SaltString},
    Argon2,
};
use axum::{extract::State, http::StatusCode, Json};
use chrono::Utc;
use jsonwebtoken::{encode, EncodingKey, Header};
use serde::{Deserialize, Serialize};
use uuid::Uuid;

#[derive(Debug, Serialize, Deserialize)]
struct Claims {
    sub: String,  // user_id
    email: String,
    exp: i64,     // expiration timestamp
}

/// POST /api/auth/register - Registrar un nuevo usuario
pub async fn register(
    State(state): State<AppState>,
    Json(payload): Json<RegisterRequest>,
) -> AppResult<(StatusCode, Json<AuthResponse>)> {
    // Validar que el email no esté vacío
    if payload.email.is_empty() || payload.password.is_empty() || payload.username.is_empty() {
        return Err(AppError::BadRequest(
            "Email, username y password son requeridos".to_string(),
        ));
    }

    // Verificar si el usuario ya existe
    let existing_user = sqlx::query_as::<_, User>(
        "SELECT * FROM users WHERE email = $1 OR username = $2"
    )
    .bind(&payload.email)
    .bind(&payload.username)
    .fetch_optional(&state.pool)
    .await?;

    if existing_user.is_some() {
        return Err(AppError::Conflict(
            "El email o username ya está registrado".to_string(),
        ));
    }

    // Hashear la contraseña con Argon2
    let salt = SaltString::generate(&mut OsRng);
    let argon2 = Argon2::default();
    let password_hash = argon2
        .hash_password(payload.password.as_bytes(), &salt)
        .map_err(|e| AppError::Internal(format!("Error al hashear password: {}", e)))?
        .to_string();

    // Insertar usuario en la base de datos
    let user = sqlx::query_as::<_, User>(
        r#"
        INSERT INTO users (id, email, username, password_hash, created_at, updated_at)
        VALUES ($1, $2, $3, $4, $5, $6)
        RETURNING *
        "#,
    )
    .bind(Uuid::new_v4())
    .bind(&payload.email)
    .bind(&payload.username)
    .bind(&password_hash)
    .bind(Utc::now())
    .bind(Utc::now())
    .fetch_one(&state.pool)
    .await?;

    // Generar JWT token
    let token = generate_jwt(&user, &state.config)?;

    Ok((
        StatusCode::CREATED,
        Json(AuthResponse {
            user: user.into(),
            token,
        }),
    ))
}

/// POST /api/auth/login - Iniciar sesión
pub async fn login(
    State(state): State<AppState>,
    Json(payload): Json<LoginRequest>,
) -> AppResult<Json<AuthResponse>> {
    // Buscar usuario por email
    let user = sqlx::query_as::<_, User>("SELECT * FROM users WHERE email = $1")
        .bind(&payload.email)
        .fetch_optional(&state.pool)
        .await?
        .ok_or_else(|| AppError::Unauthorized("Credenciales inválidas".to_string()))?;

    // Verificar contraseña
    let parsed_hash = PasswordHash::new(&user.password_hash)
        .map_err(|e| AppError::Internal(format!("Error al parsear hash: {}", e)))?;

    Argon2::default()
        .verify_password(payload.password.as_bytes(), &parsed_hash)
        .map_err(|_| AppError::Unauthorized("Credenciales inválidas".to_string()))?;

    // Generar JWT token
    let token = generate_jwt(&user, &state.config)?;

    Ok(Json(AuthResponse {
        user: user.into(),
        token,
    }))
}

/// GET /api/auth/me - Obtener usuario actual (requiere autenticación)
pub async fn me(
    State(state): State<AppState>,
    // TODO: Agregar extractor de JWT cuando implementemos el middleware
) -> AppResult<Json<UserResponse>> {
    // Por ahora retornamos un error, implementaremos esto después
    Err(AppError::Unauthorized(
        "Endpoint no implementado aún".to_string(),
    ))
}

/// Genera un JWT token para un usuario
fn generate_jwt(user: &User, config: &crate::config::Config) -> AppResult<String> {
    let expiration = Utc::now()
        .timestamp()
        + (config.jwt_expiration_hours * 3600);

    let claims = Claims {
        sub: user.id.to_string(),
        email: user.email.clone(),
        exp: expiration,
    };

    encode(
        &Header::default(),
        &claims,
        &EncodingKey::from_secret(config.jwt_secret.as_bytes()),
    )
    .map_err(|e| AppError::Internal(format!("Error al generar token: {}", e)))
}
