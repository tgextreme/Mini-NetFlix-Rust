# 🚀 Guía Rápida de Inicio - RustFlix

## ¿Qué acabas de crear?

Has creado la estructura completa de **RustFlix**, un clon de Netflix con:
- ✅ Backend en Rust con Axum
- ✅ Frontend en React + TypeScript + Tailwind
- ✅ Base de datos PostgreSQL
- ✅ Sistema de autenticación JWT preparado
- ✅ Migraciones de base de datos

## 📝 Opciones de Instalación

### Opción 1: CON Docker (recomendado si tienes Docker)
```bash
./install.sh
```

### Opción 2: SIN Docker (instalación directa)
```bash
./install-no-docker.sh
```
Este script instalará PostgreSQL en tu sistema y configurará todo automáticamente.

## 🎮 Cómo Iniciar el Proyecto

Una vez completada la instalación, necesitas **DOS terminales**:

### Terminal 1: Backend
```bash
cd backend
cargo run
```
El backend estará en: `http://localhost:3000`

### Terminal 2: Frontend
```bash
cd frontend
npm run dev
```
El frontend estará en: `http://localhost:5173`

## ✅ Verificar que Todo Funciona

1. **Verificar Backend:**
   ```bash
   curl http://localhost:3000/health
   ```
   Debería devolver: `RustFlix backend is running! 🎬`

2. **Verificar Frontend:**
   Abre tu navegador en `http://localhost:5173`
   Deberías ver la página de inicio de RustFlix

3. **Verificar PostgreSQL:**
   ```bash
   psql -U rustflix -d rustflix -h localhost
   # Contraseña: rustflix
   ```

## 📂 Estructura del Proyecto

```
Mini-Netflix Rust/
├── backend/              # API REST en Rust
│   ├── src/
│   │   ├── main.rs      # ⭐ Punto de entrada
│   │   ├── app.rs       # Configuración de la app
│   │   ├── config.rs    # Variables de entorno
│   │   ├── routes/      # Endpoints HTTP
│   │   ├── domain/      # Modelos (User, Title, etc.)
│   │   └── infra/       # DB, errores, auth
│   ├── migrations/      # SQL de creación de tablas
│   ├── Cargo.toml       # Dependencias de Rust
│   └── .env            # Configuración local
├── frontend/            # SPA con React
│   ├── src/
│   │   ├── main.tsx    # ⭐ Punto de entrada
│   │   ├── App.tsx     # Router principal
│   │   ├── api/        # Cliente HTTP
│   │   ├── pages/      # Páginas (Home, Login, etc.)
│   │   └── context/    # Estado global (Auth)
│   ├── package.json    # Dependencias de Node
│   └── vite.config.ts  # Configuración de Vite
├── docker-compose.yml   # PostgreSQL (si usas Docker)
├── SETUP.md            # Documentación completa
└── README.md           # Especificación del proyecto
```

## 🔄 Próximos Pasos (Roadmap)

Tu proyecto ya tiene la base funcionando. Los próximos pasos son:

### 1. Implementar Autenticación (Sesión 3 del Roadmap)
- [ ] Crear modelos de User en `backend/src/domain/user.rs`
- [ ] Endpoint `POST /api/auth/register`
- [ ] Endpoint `POST /api/auth/login`
- [ ] Middleware JWT

### 2. Catálogo de Títulos (Sesión 4)
- [ ] Modelos de Title, Season, Episode
- [ ] Endpoint `GET /api/titles`
- [ ] Endpoint `GET /api/titles/:slug`
- [ ] Insertar datos de prueba

### 3. Frontend - Páginas (Sesiones 7-8)
- [ ] Páginas de Login y Registro
- [ ] Página de Catálogo
- [ ] Página de Detalle
- [ ] Reproductor de vídeo

## 🛠️ Comandos Útiles

### Backend
```bash
# Compilar sin ejecutar
cargo build

# Compilar en modo release (más rápido)
cargo build --release

# Ejecutar tests
cargo test

# Ver estructura del proyecto
cargo tree
```

### Frontend
```bash
# Instalar nueva dependencia
npm install <paquete>

# Compilar para producción
npm run build

# Previsualizar build de producción
npm run preview
```

### Base de Datos
```bash
# Conectar a PostgreSQL
psql -U rustflix -d rustflix -h localhost

# Ver tablas
\dt

# Ver usuarios
SELECT * FROM users;

# Salir
\q
```

### PostgreSQL (si usaste install-no-docker.sh)
```bash
# Ver estado
sudo systemctl status postgresql

# Iniciar
sudo systemctl start postgresql

# Detener
sudo systemctl stop postgresql

# Reiniciar
sudo systemctl restart postgresql
```

## ❓ Solución de Problemas

### Error: "cargo: command not found"
Asegúrate de que Rust está instalado:
```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
source "$HOME/.cargo/env"
```

### Error: "Database connection failed"
1. Verifica que PostgreSQL está corriendo
2. Comprueba las credenciales en `backend/.env`
3. Intenta conectar manualmente: `psql -U rustflix -d rustflix -h localhost`

### Error: "Port 3000 already in use"
Mata el proceso que usa el puerto:
```bash
lsof -ti:3000 | xargs kill -9
```

### El frontend muestra errores de compilación TypeScript
Es normal antes de instalar dependencias. Ejecuta:
```bash
cd frontend
npm install
```

## 📚 Recursos

- [Documentación de Axum](https://docs.rs/axum/)
- [SQLx Documentation](https://docs.rs/sqlx/)
- [React + TypeScript](https://react-typescript-cheatsheet.netlify.app/)
- [Tailwind CSS](https://tailwindcss.com/docs)

## 🎯 ¿Por Dónde Empezar a Codear?

Sigue el README.md principal, sección **"10. Prompt maestro para Claude"**.

El siguiente paso recomendado es **implementar el sistema de autenticación**:

1. Pídele a Claude que implemente el registro de usuarios
2. Luego el login con JWT
3. Después el middleware de autenticación
4. Y así sucesivamente según el roadmap

¡Buena suerte con tu proyecto RustFlix! 🎬🦀
