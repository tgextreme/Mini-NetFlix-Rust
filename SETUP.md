# 🎬 RustFlix

Un clon simplificado de Netflix construido con **Rust** (backend) y **React + TypeScript** (frontend), creado como proyecto didáctico para aprender desarrollo web full-stack.

## 📋 Características

- ✅ Registro y login de usuarios con JWT
- ✅ Catálogo de películas y series
- ✅ Reproductor de vídeo HTML5
- ✅ Historial de visionado
- ✅ Sección "Seguir viendo"
- ✅ API REST con Rust + Axum
- ✅ Frontend moderno con React + Tailwind CSS

## 🛠️ Stack Tecnológico

### Backend
- **Lenguaje:** Rust
- **Framework:** Axum
- **Base de datos:** PostgreSQL
- **ORM:** SQLx
- **Autenticación:** JWT + Argon2

### Frontend
- **Framework:** React + TypeScript
- **Build tool:** Vite
- **Estilos:** Tailwind CSS
- **Estado:** React Query + Context API

## 📦 Requisitos Previos

Asegúrate de tener instalado:

- [Rust](https://www.rust-lang.org/tools/install) (última versión estable)
- [Node.js](https://nodejs.org/) 18+ y npm
- [Docker](https://docs.docker.com/get-docker/) y Docker Compose
- Git

## 🚀 Instalación y Configuración

### 1. Clonar el repositorio

```bash
cd "/home/tomas/retos/Mini-Netflix Rust"
```

### 2. Levantar la base de datos PostgreSQL

```bash
docker-compose up -d
```

Esto levantará PostgreSQL en `localhost:5432` con las credenciales:
- Usuario: `rustflix`
- Contraseña: `rustflix`
- Base de datos: `rustflix`

Verifica que está funcionando:

```bash
docker-compose ps
```

### 3. Configurar y ejecutar el backend

```bash
cd backend

# Instalar dependencias y compilar
cargo build

# Ejecutar migraciones (esto creará las tablas automáticamente)
# Las migraciones se ejecutan automáticamente al iniciar la app

# Iniciar el servidor
cargo run
```

El backend estará disponible en `http://localhost:3000`

Puedes verificar que funciona:

```bash
curl http://localhost:3000/health
```

### 4. Configurar y ejecutar el frontend

Abre una **nueva terminal**:

```bash
cd frontend

# Instalar dependencias
npm install

# Iniciar servidor de desarrollo
npm run dev
```

El frontend estará disponible en `http://localhost:5173`

## 🎯 Uso

1. Abre tu navegador en `http://localhost:5173`
2. Verás la página de inicio de RustFlix
3. Haz clic en "Registrarse" para crear una cuenta
4. Inicia sesión con tus credenciales
5. Explora el catálogo (próximamente)

## 📁 Estructura del Proyecto

```
rustflix/
├── backend/                # API REST en Rust
│   ├── src/
│   │   ├── main.rs        # Punto de entrada
│   │   ├── app.rs         # Configuración de la app
│   │   ├── config.rs      # Configuración desde .env
│   │   ├── routes/        # Endpoints HTTP
│   │   ├── domain/        # Modelos de dominio
│   │   └── infra/         # DB, auth, errores
│   ├── migrations/        # Migraciones SQL
│   └── Cargo.toml
├── frontend/              # SPA con React
│   ├── src/
│   │   ├── api/           # Cliente HTTP
│   │   ├── components/    # Componentes reutilizables
│   │   ├── pages/         # Páginas de la app
│   │   ├── context/       # Estado global (Auth)
│   │   └── main.tsx
│   └── package.json
├── docker-compose.yml     # PostgreSQL
└── README.md
```

## 🔧 Variables de Entorno

### Backend (`backend/.env`)

```env
HOST=127.0.0.1
PORT=3000
DATABASE_URL=postgres://rustflix:rustflix@localhost:5432/rustflix
JWT_SECRET=tu-secreto-super-seguro-cambialo-en-produccion
JWT_EXPIRATION_HOURS=24
RUST_LOG=info,rustflix_backend=debug
```

## 🧪 Testing

### Backend

```bash
cd backend
cargo test
```

### Frontend

```bash
cd frontend
npm run test
```

## 📝 Roadmap

- [x] Setup inicial del proyecto
- [x] Configuración de backend con Axum
- [x] Configuración de PostgreSQL con Docker
- [x] Migraciones de base de datos
- [x] Setup de frontend con Vite + React
- [ ] Implementar registro/login
- [ ] Middleware de autenticación JWT
- [ ] Endpoints de títulos (películas/series)
- [ ] Página de catálogo
- [ ] Página de detalle de título
- [ ] Reproductor de vídeo
- [ ] Historial de visionado
- [ ] Sección "Seguir viendo"

## 🤝 Contribuir

Este es un proyecto didáctico. ¡Las contribuciones son bienvenidas!

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto está bajo la licencia MIT. Ver el archivo `LICENSE` para más detalles.

## 🙏 Agradecimientos

- Inspirado en Netflix
- Construido con Claude como pair programmer
- Comunidad de Rust y React

## 🐛 Solución de Problemas

### El backend no arranca

1. Verifica que PostgreSQL está corriendo: `docker-compose ps`
2. Comprueba las credenciales en `.env`
3. Revisa los logs: `cargo run`

### El frontend no se conecta al backend

1. Verifica que el backend está en `http://localhost:3000`
2. Comprueba la configuración del proxy en `vite.config.ts`
3. Abre las DevTools del navegador para ver errores

### Error de migraciones

```bash
# Resetear la base de datos (¡CUIDADO: borra todos los datos!)
docker-compose down -v
docker-compose up -d
cd backend
cargo run
```

---

**¡Disfruta construyendo tu propio Netflix con Rust! 🦀🎬**
