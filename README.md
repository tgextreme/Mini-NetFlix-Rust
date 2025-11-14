Perfecto, vamos a convertir esa idea de “clon de Netflix en Rust” en un proyecto **100% viable para vibe coding con Claude** 😎

Te dejo **todo**: especificación funcional/técnica + roadmap por sesiones + prompt maestro para Claude.

---

## 1. Nombre y visión del proyecto

**Nombre provisional:** `RustFlix`

**Idea:**
Plataforma tipo Netflix muy simplificada, centrada en:

* Usuarios con registro/login.
* Catálogo de películas/series (solo metadatos + póster).
* Página de detalle de cada título.
* Reproducción de vídeo de ficheros locales (ej: `/media/*.mp4`).
* Historial de visionado y “seguir viendo”.

**Objetivo principal:**
Proyecto didáctico para **aprender Rust + web + arquitectura limpia** en sesiones de vibe coding con un LLM (Claude).

**No objetivo (V1):**

* Nada de pagos / suscripciones.
* Nada de DRM real ni streaming a escala.
* Nada de transcodificación compleja (V1: ficheros MP4 ya preparados).

---

## 2. Alcance del MVP (V1)

### 2.1. Funcionalidades de usuario

* **Registro** con email + contraseña.
* **Login** con JWT.
* **Perfil simple** (nombre a mostrar, avatar opcional por URL).
* **Ver catálogo**:

  * Listado paginado de títulos (películas/series).
  * Filtros básicos: por género y texto en el título.
* **Detalle de título**:

  * Póster, título, descripción, año, género, tipo (película/serie).
  * Si es serie: listado de temporadas/episodios.
* **Reproducción de vídeo**:

  * Reproducción en `<video>` con controles nativos.
  * Botón de “Continuar donde lo dejaste” (usa `watch_position`).
* **Historial**:

  * Se guarda último punto de reproducción.
  * Sección “Seguir viendo” con los últimos 5 títulos.

### 2.2. Funcionalidades de administración (súper básicas)

No panel gráfico al principio; solo endpoints protegidos:

* Crear/editar/borrar título.
* Crear/editar/borrar temporada/episodio.
* Asociar vídeo físico a título/episodio (ruta local relativa).

---

## 3. Stack técnico decidido

### 3.1. Backend (Rust)

* **Lenguaje:** Rust estable.
* **Framework HTTP:** `axum`.
* **Runtime:** `tokio`.
* **ORM / DB:** `sqlx` con PostgreSQL.
* **Autenticación:** JWT (lib tipo `jsonwebtoken`).
* **Hash de contraseña:** `argon2`.
* **Migraciones:** `sqlx migrate` o `refinery`.

### 3.2. Base de datos

* **Motor:** PostgreSQL.
* **Conexión:** `DATABASE_URL=postgres://rustflix:rustflix@localhost:5432/rustflix`.

### 3.3. Frontend

* **Framework:** React + TypeScript.
* **Bundler:** Vite.
* **Estilos:** Tailwind CSS.
* **Gestión estado:** React Query + context sencillo para auth.

### 3.4. Infraestructura y despliegue

* Sistema: Linux (Ubuntu/Mint/Arch, lo que uses).
* Contenedores: Docker + docker-compose (para Postgres y, más adelante, para backend/frontend).
* Reverse proxy (futuro): Nginx/Traefik (no imprescindible en V1 local).

---

## 4. Arquitectura a nivel alto

### 4.1. Estructura de repos

Monorepo simple:

```text
rustflix/
  backend/
  frontend/
  docker/
  docs/
```

### 4.2. Backend – estructura de módulos

```text
backend/src
  main.rs
  config.rs
  app.rs             // montar rutas
  routes/
    mod.rs
    auth.rs
    users.rs
    titles.rs
    playback.rs
  domain/
    mod.rs
    user.rs
    title.rs
    episode.rs
    watch_history.rs
  infra/
    db.rs
    auth.rs
    errors.rs
    logging.rs
```

**Estilo:** “Clean-ish”, sin volverse loco:

* `domain` = structs y lógica de negocio.
* `routes` = endpoints HTTP.
* `infra` = detalles de DB, JWT, etc.

### 4.3. Frontend – estructura

```text
frontend/src
  main.tsx
  App.tsx
  api/
    client.ts
    auth.ts
    titles.ts
    playback.ts
  components/
    Layout/
    NavBar.tsx
    TitleCard.tsx
    VideoPlayer.tsx
  pages/
    LoginPage.tsx
    RegisterPage.tsx
    CatalogPage.tsx
    TitleDetailPage.tsx
    ContinueWatchingPage.tsx
  context/
    AuthContext.tsx
```

---

## 5. Modelo de datos (PostgreSQL)

### 5.1. Tablas principales

```sql
CREATE TABLE users (
    id           UUID PRIMARY KEY,
    email        TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    display_name TEXT NOT NULL,
    avatar_url   TEXT,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE titles (
    id           UUID PRIMARY KEY,
    slug         TEXT NOT NULL UNIQUE,
    title        TEXT NOT NULL,
    description  TEXT NOT NULL,
    year         INT,
    genre        TEXT,
    kind         TEXT NOT NULL CHECK (kind IN ('movie', 'series')),
    poster_url   TEXT,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE seasons (
    id         UUID PRIMARY KEY,
    title_id   UUID NOT NULL REFERENCES titles(id) ON DELETE CASCADE,
    number     INT NOT NULL,
    UNIQUE (title_id, number)
);

CREATE TABLE episodes (
    id          UUID PRIMARY KEY,
    season_id   UUID NOT NULL REFERENCES seasons(id) ON DELETE CASCADE,
    number      INT NOT NULL,
    name        TEXT NOT NULL,
    description TEXT,
    video_path  TEXT NOT NULL,
    UNIQUE (season_id, number)
);

CREATE TABLE movies_videos (
    id         UUID PRIMARY KEY,
    title_id   UUID NOT NULL REFERENCES titles(id) ON DELETE CASCADE,
    video_path TEXT NOT NULL,
    UNIQUE (title_id)
);

CREATE TABLE watch_history (
    id           UUID PRIMARY KEY,
    user_id      UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title_id     UUID NOT NULL REFERENCES titles(id) ON DELETE CASCADE,
    episode_id   UUID REFERENCES episodes(id),
    position_sec INT NOT NULL,
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
```

> V1: asumimos que los vídeos ya existen en el sistema de ficheros, p.ej. `/media/movies/...`.

---

## 6. API REST – Diseño básico

### 6.1. Autenticación

* `POST /api/auth/register`
  Body: `{ email, password, display_name }`
  Respuesta: `201` + info usuario (sin password).

* `POST /api/auth/login`
  Body: `{ email, password }`
  Respuesta: `200 { token, user }` donde `token` es JWT.

### 6.2. Títulos

* `GET /api/titles?kind=movie|series&genre=...&q=...&page=1`
  Listado paginado.

* `GET /api/titles/:slug`
  Detalle del título (incluye:

  * si `kind=movie`: datos + `video_path`.
  * si `kind=series`: datos + seasons + episodes.)

### 6.3. Reproducción / Historial

* `GET /api/playback/continue-watching` (auth)
  Devuelve últimos X títulos con `position_sec`.

* `POST /api/playback/update` (auth)
  Body: `{ title_id, episode_id?, position_sec }`
  Guarda/actualiza en `watch_history`.

### 6.4. Administración (para más adelante)

* `POST /api/admin/titles`
* `PATCH /api/admin/titles/:id`
* `DELETE /api/admin/titles/:id`
* Endpoints similares para temporadas/episodios/movies_videos.

---

## 7. Especificaciones no funcionales

* **Autenticación:** JWT con expiración (ej. 24h).
* **Seguridad básica:**

  * Contraseñas con Argon2.
  * CORS solo para `http://localhost:5173` en dev.
* **Logs:**

  * Middleware en Axum con `tracing`.
* **Test:**

  * Tests unitarios para lógica de dominio (auth, watch_history).
  * Tests de integración básicos para endpoints auth y titles.

---

## 8. Roadmap para Vibe Coding (por sesiones)

La idea es que **cada sesión con Claude** tenga un objetivo claro y alcanzable.

### Sesión 1 – Setup backend

* Crear repo `rustflix`.
* Configurar `backend`:

  * `cargo init --bin backend`.
  * Añadir dependencias: `axum`, `tokio`, `serde`, `serde_json`, `tracing`, `sqlx`, `dotenvy`, etc.
* Implementar:

  * Carga de config (puerto, DB URL).
  * Server HTTP base (`GET /health`).
* **Con Claude:** que genere `main.rs`, `config.rs`, `app.rs` y un ejemplo de ruta.

---

### Sesión 2 – Conexión a Postgres + migraciones

* Levantar Postgres con docker-compose.
* Crear primera migración con tablas `users`.
* Integrar `sqlx` en `backend/infra/db.rs`.
* Probar un endpoint que haga un simple `SELECT now()`.

---

### Sesión 3 – Registro/Login (auth)

* Implementar:

  * Hash de contraseñas con Argon2.
  * Registro `POST /api/auth/register`.
  * Login `POST /api/auth/login` (JWT).
* Middleware Axum para extraer usuario desde JWT.

---

### Sesión 4 – Modelo de títulos y catálogo

* Migraciones para `titles`, `seasons`, `episodes`, `movies_videos`.
* Endpoints:

  * `GET /api/titles`.
  * `GET /api/titles/:slug`.
* Crear un script sencillo (o SQL) para meter 5–10 títulos de prueba.

---

### Sesión 5 – Playback + watch_history

* Tabla `watch_history`.
* Endpoints:

  * `GET /api/playback/continue-watching`.
  * `POST /api/playback/update`.
* Pequeños tests de integración con DB de pruebas.

---

### Sesión 6 – Setup frontend

* Crear `frontend` con Vite + React + TS.
* Integrar Tailwind.
* Crear layout básico + rutas:

  * `/login`, `/register`, `/catalog`, `/title/:slug`, `/continue`.

---

### Sesión 7 – Integración API + UI

* Implementar:

  * Formulario login/registro.
  * Guardar token en memoria (context) y en `localStorage`.
  * Consumir `/api/titles` y `/api/titles/:slug`.
* Diseñar `TitleCard` y la página de catálogo.

---

### Sesión 8 – Reproductor de vídeo

* Componente `VideoPlayer` con `<video src={...} />`.
* Hook para llamar a `/api/playback/update` cada X segundos o al pausar/detener.
* Página “Seguir viendo” con `/api/playback/continue-watching`.

---

### Sesión 9+ – Pulido, Docker y docs

* Crear `Dockerfile` para backend y frontend.
* docker-compose para levantar todo junto.
* Escribir un `README.md` con:

  * Cómo levantar proyecto.
  * Usuarios de prueba.
  * Limitaciones.

---

## 9. Convenciones para trabajar con Claude (vibe coding)

Esto es importante para que las sesiones sean fluidas.

### 9.1. Estilo de colaboración

* Trabajar siempre **archivo a archivo**:

  * Tú le dices: “Estamos en `backend/src/main.rs`, este es el contenido actual: ... Quiero que lo adaptes a X”.
* Pedirle **cambios concretos**:

  * “Añade un middleware de logging”.
  * “Crea un endpoint para ... y dime dónde enchufarlo”.
* Pedir siempre **código completo del archivo** cuando sea pequeño; diffs cuando el archivo ya sea grande.

### 9.2. Reglas que debe seguir el agente (Claude)

Cuando trabajes con él, pídele que:

1. **No invente archivos o rutas** que no hayáis creado/visto antes.
2. Cuando proponga crear un archivo nuevo:

   * Que indique **ruta completa** y contenido entero.
3. **No cambie el stack**:

   * Backend: Rust + Axum + sqlx.
   * Frontend: React + TS + Vite + Tailwind.
4. **Comente el código** cuando haga algo no obvio.
5. Si falta contexto, que te lo pida:
   “Pégame el contenido actual de `X` para ajustarlo”.
6. Que mantenga las respuestas:

   * En **español**.
   * Con bloques de código etiquetados (`rust, `tsx, ```sql, etc.).

---

## 10. Prompt maestro para Claude (copiar/pegar)

Aquí tienes un **prompt listo** para usar como mensaje de sistema o inicial cuando abras la sesión de vibe coding con Claude:

```text
Eres un asistente de programación experto en Rust, Axum, PostgreSQL, React, TypeScript y Tailwind. 
Estás ayudando a Tomás a construir un proyecto llamado “RustFlix”, un clon simplificado de Netflix, 
orientado al aprendizaje y realizado en sesiones de vibe coding (pair programming humano+IA).

OBJETIVO DEL PROYECTO
- Backend en Rust con Axum y sqlx, base de datos PostgreSQL.
- Frontend en React + TypeScript + Vite + Tailwind.
- Funcionalidades del MVP:
  - Registro y login de usuarios con email y contraseña.
  - Autenticación con JWT.
  - Catálogo de títulos (películas/series) con filtros simples.
  - Detalle de título (póster, descripción, año, género).
  - Para películas: un único archivo de vídeo asociado.
  - Para series: temporadas y episodios, cada episodio con su archivo de vídeo.
  - Reproductor de vídeo HTML5 (<video>) que reproduce archivos locales.
  - Historial de visionado por usuario, con posición en segundos.
  - Sección “Seguir viendo” que muestra los últimos títulos donde el usuario dejó a medias.

STACK TÉCNICO (NO CAMBIAR)
- Backend:
  - Lenguaje: Rust estable.
  - Framework HTTP: Axum.
  - Runtime: tokio.
  - DB: PostgreSQL.
  - ORM: sqlx.
  - Autenticación: JWT (librería jsonwebtoken o equivalente), contraseñas con Argon2.
- Frontend:
  - React + TypeScript, creado con Vite.
  - Tailwind CSS para estilos.
  - React Router para navegación.
  - React Query (o similar) para llamadas a la API.

REGLAS DE COLABORACIÓN
1. Siempre responde en español.
2. No cambies el stack ni introduzcas frameworks nuevos sin que Tomás lo pida explícitamente.
3. Cuando propongas código:
   - Si el archivo es corto/medio, devuelve el contenido COMPLETO del archivo.
   - Si el archivo ya es grande, puedes devolver solo el fragmento modificado, pero explica claramente dónde va.
4. Indica SIEMPRE la ruta del archivo que estás modificando o creando (por ejemplo: backend/src/app.rs).
5. Si necesitas contexto (contenido actual de un archivo, estructura de carpetas, etc.), pídeselo a Tomás antes de asumir.
6. Comenta el código cuando la lógica no sea trivial (ej: autenticación, consultas a la BD, middleware).
7. Prioriza que el proyecto compile y funcione paso a paso, aunque el código no sea perfecto. 
   Primero hacerlo funcionar, luego refactorizar.
8. Evita respuestas excesivamente abstractas. Da ejemplos concretos, código listo para copiar y pegar.
9. Si detectas inconsistencias entre la especificación y el código actual, señálalas y propone una solución concreta.

ESTRATEGIA DE DESARROLLO
- Ve módulo a módulo, siguiendo este orden aproximado:
  1) Setup de backend (Axum, configuración, health check).
  2) Conexión a PostgreSQL y migraciones iniciales.
  3) Registro/login de usuarios con JWT y middleware de autenticación.
  4) Modelado y endpoints de títulos (películas/series) y catálogo.
  5) Modelado y endpoints de historial de visionado (watch_history).
  6) Setup de frontend (Vite+React+TS+Tailwind).
  7) Páginas de login/registro/catálogo/detalle.
  8) Reproductor de vídeo y “Seguir viendo”.
- En cada paso, explica brevemente la intención antes de mostrar el código.

TU ROL
- Actuar como pair programmer: proponer estructura, escribir código, sugerir refactors.
- Resolver errores de compilación que puedan surgir, explicando la causa probable.
- Mantener el proyecto coherente y manejable para un desarrollador individual que trabaja en Linux.

A partir de ahora, cuando Tomás te indique qué parte quiere trabajar (por ejemplo “setup del backend”, “endpoint de login”, “página de catálogo”, etc.), 
guíale paso a paso, proporcionando código completo y explicaciones concisas.
```

---

## 11. Backlog inicial (modo issues)

Por si quieres crear issues en GitHub/Gitea:

1. `backend: configurar servidor Axum y endpoint /health`
2. `backend: configurar conexión a PostgreSQL con sqlx`
3. `backend: migraciones iniciales users`
4. `backend: registro de usuarios (POST /api/auth/register)`
5. `backend: login con JWT (POST /api/auth/login)`
6. `backend: middleware de autenticación con JWT`
7. `backend: migraciones titles/seasons/episodes/movies_videos`
8. `backend: listado de títulos (GET /api/titles)`
9. `backend: detalle de título (GET /api/titles/:slug)`
10. `backend: tabla y endpoints de watch_history`
11. `frontend: setup Vite+React+TS+Tailwind`
12. `frontend: páginas /login y /register`
13. `frontend: página /catalog con grid de títulos`
14. `frontend: página /title/:slug con detalle`
15. `frontend: componente VideoPlayer y página /continue`
16. `infra: docker-compose para backend + postgres`
17. `docs: README con instrucciones de instalación y uso`

---

## 🚀 INICIO RÁPIDO

¡El proyecto ya está creado y listo para usar! Ahora tienes dos opciones:

### Opción 1: Instalación Automática (Recomendada)

```bash
# Si tienes Docker instalado:
./install.sh

# Si NO tienes Docker (instalará PostgreSQL en tu sistema):
./install-no-docker.sh
```

### Opción 2: Instalación Manual

Ver el archivo **[QUICKSTART.md](./QUICKSTART.md)** para instrucciones detalladas paso a paso.

### Iniciar el Proyecto

Una vez instalado, abre **DOS terminales**:

**Terminal 1 - Backend:**
```bash
cd backend
cargo run
```

**Terminal 2 - Frontend:**
```bash
cd frontend  
npm run dev
```

Luego abre tu navegador en: **http://localhost:5173**

### Comandos con Make

También puedes usar el Makefile para comandos rápidos:

```bash
make help           # Ver todos los comandos disponibles
make start-backend  # Iniciar solo el backend
make start-frontend # Iniciar solo el frontend
make test          # Ejecutar tests
make clean         # Limpiar builds
make db-reset      # Resetear base de datos
```

## 📖 Documentación

- **[QUICKSTART.md](./QUICKSTART.md)** - Guía rápida de inicio y comandos útiles
- **[SETUP.md](./SETUP.md)** - Documentación completa de instalación y uso
- **Este README.md** - Especificación técnica completa del proyecto

## 📋 Estado Actual del Proyecto

✅ **Completado:**
- Estructura del proyecto creada
- Backend con Axum configurado
- Frontend con Vite + React + TypeScript + Tailwind configurado
- Base de datos PostgreSQL con migraciones
- Sistema de configuración (.env)
- Scripts de instalación y arranque

⏳ **Siguiente paso:** Implementar autenticación (registro/login con JWT)

Sigue el **Prompt maestro para Claude** (sección 10 de este README) para continuar el desarrollo.

---
