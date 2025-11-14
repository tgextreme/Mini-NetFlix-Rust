# 🤖 Prompts Listos para Claude

Este archivo contiene prompts específicos para cada sesión de desarrollo con Claude.  
Copia y pega el prompt correspondiente a la sesión que vayas a trabajar.

---

## 📋 Prompt Base (Úsalo al inicio de cada sesión)

```
Eres un asistente experto en Rust, Axum, PostgreSQL, React y TypeScript.
Estoy trabajando en RustFlix, un clon simplificado de Netflix.

Stack técnico:
- Backend: Rust + Axum + SQLx + PostgreSQL + JWT + Argon2
- Frontend: React + TypeScript + Vite + Tailwind CSS

REGLAS:
1. Responde en español
2. No cambies el stack tecnológico
3. Proporciona código completo y funcional
4. Indica siempre la ruta del archivo
5. Comenta el código cuando no sea obvio
6. Si necesitas contexto, pídelo antes de continuar

Estado actual: [DESCRIBE AQUÍ DÓNDE ESTÁS EN EL PROYECTO]
```

---

## 🔐 Sesión 3: Autenticación (Registro y Login con JWT)

```
Estoy trabajando en RustFlix (backend en Rust + Axum + SQLx + PostgreSQL).
Necesito implementar el sistema completo de autenticación con JWT y Argon2.

CONTEXTO:
- Ya existe la tabla `users` en PostgreSQL con: id (UUID), email, password_hash, display_name, avatar_url, created_at
- Ya existe el sistema de configuración con Config struct que tiene: jwt_secret, jwt_expiration_hours
- Ya existe el sistema de errores AppError y tipo AppResult<T>
- El pool de SQLx está disponible en el estado de la aplicación

POR FAVOR, CREA ESTOS ARCHIVOS:

1. backend/src/domain/user.rs
   - struct User (mapea desde la tabla users)
   - struct CreateUserDto (para registro: email, password, display_name)
   - struct LoginDto (para login: email, password)
   - struct UserResponse (lo que devuelve la API, sin password_hash)

2. backend/src/infra/auth.rs
   - fn hash_password(password: &str) -> Result<String> usando Argon2
   - fn verify_password(password: &str, hash: &str) -> Result<bool>
   - struct Claims (para JWT: user_id, email, exp)
   - fn generate_jwt(user_id: Uuid, email: String, secret: &str, expiration_hours: i64) -> Result<String>
   - fn decode_jwt(token: &str, secret: &str) -> Result<Claims>

3. backend/src/routes/auth.rs
   - async fn register(State(pool), Json(dto)) -> Result<Json<UserResponse>>
     * Validar que el email no exista
     * Hash de la contraseña
     * Insertar usuario en BD
     * Retornar usuario (sin password_hash)
   
   - async fn login(State(pool), State(config), Json(dto)) -> Result<Json<LoginResponse>>
     * Buscar usuario por email
     * Verificar contraseña
     * Generar JWT
     * Retornar { token, user }

4. ACTUALIZA backend/src/routes/mod.rs
   - Añade: mod auth;
   - Añade las rutas POST /api/auth/register y POST /api/auth/login al router

5. ACTUALIZA backend/src/domain/mod.rs
   - Añade: pub mod user;

6. ACTUALIZA backend/src/infra/mod.rs
   - Añade: pub mod auth;

IMPORTANTE:
- Usa sqlx::query_as! para las consultas a BD
- Maneja todos los errores con AppError
- La contraseña debe tener mínimo 6 caracteres
- El email debe ser válido (puedes validar con regex simple)
- Usa Argon2 con configuración por defecto
- El JWT debe tener expiración

Dame el código completo de cada archivo.
```

---

## 🛡️ Sesión 3.5: Middleware de Autenticación

```
Necesito crear un middleware de autenticación JWT para Axum que:
1. Extraiga el token del header Authorization (formato: "Bearer <token>")
2. Valide el token con la función decode_jwt
3. Extraiga el user_id y lo ponga disponible para los handlers
4. Retorne 401 si el token es inválido o no existe

CONTEXTO:
- Ya existe backend/src/infra/auth.rs con decode_jwt()
- Ya existe AppError para manejar errores
- Necesito aplicar este middleware solo a rutas protegidas

POR FAVOR:
1. Crea una struct AuthUser en backend/src/infra/auth.rs
2. Implementa FromRequestParts para AuthUser
3. Muéstrame cómo usarlo en un handler de ejemplo
4. Explica cómo proteger rutas específicas

Dame el código completo con comentarios.
```

---

## 📚 Sesión 4: Catálogo de Títulos

```
Necesito implementar el sistema de catálogo de títulos (películas y series) en RustFlix.

CONTEXTO:
- Tablas existentes: titles, seasons, episodes, movies_videos
- Backend: Rust + Axum + SQLx
- Ya existe sistema de errores y autenticación

ENDPOINTS A CREAR:

1. GET /api/titles?kind=movie|series&genre=ACTION&q=search&page=1&per_page=20
   - Listar títulos con filtros opcionales
   - Paginación
   - Retornar: { titles: [...], total: number, page: number }

2. GET /api/titles/:slug
   - Detalle completo de un título
   - Si es película: incluir movie_video
   - Si es serie: incluir seasons con sus episodes

POR FAVOR, CREA:

1. backend/src/domain/title.rs con:
   - struct Title
   - struct Season
   - struct Episode
   - struct MovieVideo
   - struct TitleDetail (con relaciones)
   - struct TitleListItem
   - struct TitlesResponse (para paginación)

2. backend/src/routes/titles.rs con:
   - async fn list_titles(...) -> Result<Json<TitlesResponse>>
   - async fn get_title_by_slug(...) -> Result<Json<TitleDetail>>

3. ACTUALIZA backend/src/routes/mod.rs para incluir estas rutas

4. SCRIPT SQL (data/seed_titles.sql) con datos de prueba:
   - 5 películas
   - 2 series con temporadas y episodios

Dame el código completo y comentado.
```

---

## 🎬 Sesión 5: Historial de Visionado

```
Necesito implementar el sistema de historial de visionado y "Seguir viendo".

CONTEXTO:
- Tabla watch_history ya existe
- Necesito endpoints protegidos (requieren autenticación)
- Backend: Rust + Axum + SQLx

ENDPOINTS A CREAR:

1. POST /api/playback/update (protegido)
   Body: { title_id, episode_id?, position_sec }
   - Guardar/actualizar posición de reproducción
   - Si el registro existe, actualizar; si no, crear

2. GET /api/playback/continue-watching (protegido)
   - Retornar últimos 5 títulos vistos por el usuario
   - Incluir información del título
   - Ordenar por updated_at DESC

3. GET /api/playback/position/:title_id/:episode_id? (protegido)
   - Obtener posición guardada de un título/episodio

POR FAVOR, CREA:

1. backend/src/domain/watch_history.rs
2. backend/src/routes/playback.rs
3. ACTUALIZA backend/src/routes/mod.rs

Dame el código completo con manejo de errores.
```

---

## ⚛️ Sesión 7: Frontend - Login y Registro

```
Necesito crear las páginas de login y registro en el frontend de RustFlix.

CONTEXTO:
- React + TypeScript + Tailwind CSS
- Ya existe AuthContext con login() y logout()
- Ya existe apiClient configurado con Axios
- Backend disponible en http://localhost:3000

POR FAVOR, CREA:

1. frontend/src/api/auth.ts con:
   - interface RegisterDto
   - interface LoginDto
   - interface LoginResponse
   - async function register(dto: RegisterDto)
   - async function login(dto: LoginDto)

2. frontend/src/pages/LoginPage.tsx
   - Formulario con email y password
   - Validación básica
   - Llamar a login() del AuthContext al éxito
   - Redirigir a /catalog después del login
   - Link a /register
   - Estilos bonitos con Tailwind (tema oscuro tipo Netflix)

3. frontend/src/pages/RegisterPage.tsx
   - Formulario con email, password, display_name
   - Validación (email válido, password >= 6 chars)
   - Crear cuenta y hacer login automático
   - Redirigir a /catalog
   - Link a /login

4. ACTUALIZA frontend/src/App.tsx
   - Añadir rutas /login y /register

DISEÑO:
- Fondo oscuro (#141414)
- Logo "RustFlix" en rojo (#E50914)
- Formularios centrados
- Botones con hover effects
- Mensajes de error en rojo

Dame el código completo con tipos de TypeScript.
```

---

## 📺 Sesión 8: Catálogo y Detalle

```
Necesito crear la página de catálogo y la página de detalle de títulos.

CONTEXTO:
- Frontend: React + TypeScript + Tailwind
- Backend endpoints: GET /api/titles y GET /api/titles/:slug
- Diseño tipo Netflix

POR FAVOR, CREA:

1. frontend/src/api/titles.ts
   - Funciones para fetchTitles() y fetchTitleBySlug()

2. frontend/src/components/TitleCard.tsx
   - Card con póster, título, año, género
   - Click redirige a /title/:slug
   - Hover effect (escala y sombra)

3. frontend/src/pages/CatalogPage.tsx
   - Grid responsive de TitleCard
   - Filtros: búsqueda, género, tipo (película/serie)
   - Paginación
   - Usar React Query para fetch

4. frontend/src/pages/TitleDetailPage.tsx
   - Mostrar póster grande, título, descripción, año, género
   - Si es película: botón "Ver ahora"
   - Si es serie: mostrar temporadas y episodios
   - Botón "Continuar desde X:XX" si hay historial

5. ACTUALIZA frontend/src/App.tsx
   - Añadir rutas /catalog y /title/:slug (protegidas)

DISEÑO:
- Tema oscuro tipo Netflix
- Grid responsive (1-2-3-4 columnas según viewport)
- Transiciones suaves
- Loading states bonitos

Dame el código completo y comentado.
```

---

## 🎥 Sesión 9: Reproductor de Vídeo

```
Necesito crear un reproductor de vídeo HTML5 que:
1. Reproduzca archivos MP4 locales
2. Guarde la posición cada 10 segundos
3. Permita continuar desde donde se dejó

CONTEXTO:
- React + TypeScript
- Backend endpoint: POST /api/playback/update
- Archivos de vídeo en: /media/*.mp4 (servidos por el backend)

POR FAVOR, CREA:

1. frontend/src/components/VideoPlayer.tsx
   - <video> HTML5 con controles
   - Hook useEffect para guardar posición cada 10s
   - Props: videoUrl, titleId, episodeId?, initialPosition?
   - Fullscreen support

2. frontend/src/pages/WatchPage.tsx
   - Ruta: /watch/:titleId/:episodeId?
   - Obtener información del título
   - Obtener posición guardada
   - Renderizar VideoPlayer
   - Botón "Volver"

3. frontend/src/pages/ContinueWatchingPage.tsx
   - Mostrar títulos con progreso
   - Barra de progreso visual
   - Click redirige a /watch con posición guardada

4. ACTUALIZA frontend/src/api/playback.ts
   - Funciones para update, getContinueWatching, getPosition

5. ACTUALIZA frontend/src/App.tsx
   - Añadir rutas

IMPORTANTE:
- Manejar pausas y fin de vídeo
- Responsive
- Loading states

Dame el código completo.
```

---

## 🐳 Sesión 10: Docker y Despliegue

```
Necesito crear Dockerfiles para producción y mejorar el docker-compose.

POR FAVOR, CREA:

1. backend/Dockerfile
   - Multi-stage build
   - Stage 1: compilar con cargo build --release
   - Stage 2: imagen mínima con el binario

2. frontend/Dockerfile
   - Build de producción con npm run build
   - Servir con nginx

3. docker-compose.prod.yml
   - PostgreSQL
   - Backend
   - Frontend
   - Red interna
   - Volúmenes para datos persistentes

4. nginx.conf para el frontend

5. .dockerignore para ambos proyectos

6. README_DOCKER.md con instrucciones de despliegue

Dame los archivos completos y explicaciones.
```

---

## 💡 Consejos para Usar Estos Prompts

1. **Copia el Prompt Base** al inicio de cada sesión nueva con Claude
2. **Añade contexto específico** sobre tu progreso actual
3. **Pega el prompt de la sesión** que quieras trabajar
4. **Revisa el código generado** antes de copiarlo
5. **Compila y prueba** después de cada cambio
6. **Pregunta dudas** sobre el código generado

## 📝 Template para Reportar Errores a Claude

```
Estoy trabajando en [SESIÓN] de RustFlix.

PROBLEMA:
[Describe el error o comportamiento inesperado]

CÓDIGO ACTUAL:
[Pega el código relevante]

ERROR:
[Pega el mensaje de error completo]

¿Puedes ayudarme a solucionarlo?
```

---

¡Usa estos prompts para avanzar rápidamente en el desarrollo! 🚀
