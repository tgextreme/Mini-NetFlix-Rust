# ⚡ Comandos Rápidos - RustFlix

Guía de referencia rápida para los comandos más útiles del proyecto.

## 🚀 Inicio Rápido

### Levantar Todo el Proyecto

```bash
# Terminal 1 - Backend
cd /home/tomas/retos/Mini-Netflix\ Rust/backend
cargo run

# Terminal 2 - Frontend (en otra terminal)
cd /home/tomas/retos/Mini-Netflix\ Rust/frontend
npm run dev
```

Luego abre: **http://localhost:5173**

## 🗄️ PostgreSQL

### Gestión del Servicio

```bash
# Ver estado
sudo systemctl status postgresql

# Iniciar
sudo systemctl start postgresql

# Detener
sudo systemctl stop postgresql

# Reiniciar
sudo systemctl restart postgresql

# Habilitar al inicio
sudo systemctl enable postgresql
```

### Conectar a la Base de Datos

```bash
# Conectar como usuario rustflix_user
psql -U rustflix_user -d rustflix_db
# Contraseña: rustflix_pass

# Conectar como superusuario postgres
sudo -u postgres psql

# Conectar y ejecutar comando
psql -U rustflix_user -d rustflix_db -c "SELECT * FROM users;"
```

### Comandos Dentro de psql

```sql
-- Listar todas las bases de datos
\l

-- Conectar a una base de datos
\c rustflix_db

-- Listar todas las tablas
\dt

-- Describir una tabla
\d users

-- Ver datos de una tabla
SELECT * FROM users;

-- Salir
\q
```

### Reset Completo de la Base de Datos

```bash
# CUIDADO: Esto borra TODO
sudo -u postgres psql << EOF
DROP DATABASE IF EXISTS rustflix_db;
DROP USER IF EXISTS rustflix_user;
CREATE USER rustflix_user WITH PASSWORD 'rustflix_pass';
CREATE DATABASE rustflix_db OWNER rustflix_user;
GRANT ALL PRIVILEGES ON DATABASE rustflix_db TO rustflix_user;
EOF
```

## 🦀 Backend (Rust)

### Compilación y Ejecución

```bash
cd backend

# Solo verificar errores (rápido)
cargo check

# Compilar (sin ejecutar)
cargo build

# Compilar modo release (optimizado)
cargo build --release

# Ejecutar en modo desarrollo
cargo run

# Ejecutar en modo release
cargo run --release

# Compilar y ejecutar con logs detallados
RUST_LOG=debug cargo run
```

### Testing

```bash
cd backend

# Ejecutar todos los tests
cargo test

# Ejecutar tests con output
cargo test -- --show-output

# Ejecutar un test específico
cargo test test_name

# Ejecutar tests y mostrar prints
cargo test -- --nocapture
```

### Formateo y Linting

```bash
cd backend

# Formatear código
cargo fmt

# Verificar formato sin cambiar
cargo fmt -- --check

# Linter (clippy)
cargo clippy

# Clippy estricto
cargo clippy -- -D warnings

# Fix automático de algunos warnings
cargo fix
```

### Limpieza

```bash
cd backend

# Limpiar artifacts de compilación
cargo clean

# Limpiar y recompilar
cargo clean && cargo build

# Ver tamaño de dependencias
du -sh target/
```

### Gestión de Dependencias

```bash
cd backend

# Actualizar dependencias
cargo update

# Añadir una dependencia
cargo add nombre_crate

# Remover una dependencia
cargo remove nombre_crate

# Ver árbol de dependencias
cargo tree

# Buscar dependencias obsoletas
cargo outdated
```

## 🗃️ SQLx (Migraciones)

### Comandos Básicos

```bash
# URL de conexión (cópiala para usar en comandos)
DATABASE_URL="postgres://rustflix_user:rustflix_pass@localhost/rustflix_db"

# Ejecutar migraciones
sqlx migrate run --database-url "$DATABASE_URL"

# Ver estado de migraciones
sqlx migrate info --database-url "$DATABASE_URL"

# Revertir última migración
sqlx migrate revert --database-url "$DATABASE_URL"

# Crear nueva migración
sqlx migrate add nombre_descriptivo

# Ejemplo: crear migración para tabla ratings
sqlx migrate add create_ratings_table
```

### Usando .env

```bash
# Si tienes DATABASE_URL en .env, puedes omitir --database-url
cd backend
sqlx migrate run
sqlx migrate info
```

### Verificar Schema

```bash
# Preparar queries (offline mode)
cargo sqlx prepare

# Verificar que queries sean válidas
cargo sqlx prepare --check
```

## 📦 Frontend (Node.js)

### Gestión de Dependencias

```bash
cd frontend

# Instalar dependencias
npm install

# Instalar dependencia de producción
npm install nombre-paquete

# Instalar dependencia de desarrollo
npm install -D nombre-paquete

# Actualizar dependencias
npm update

# Auditar seguridad
npm audit

# Fix de vulnerabilidades
npm audit fix
```

### Desarrollo

```bash
cd frontend

# Modo desarrollo (con hot reload)
npm run dev

# Compilar para producción
npm run build

# Preview de build de producción
npm run preview

# Linter
npm run lint

# Formatear con Prettier (si está configurado)
npm run format
```

### Limpieza

```bash
cd frontend

# Limpiar node_modules y reinstalar
rm -rf node_modules package-lock.json
npm install

# Limpiar build
rm -rf dist

# Limpiar caché de npm
npm cache clean --force
```

## 🐳 Docker (Para Futuro)

```bash
# Levantar solo PostgreSQL con Docker
docker-compose up -d postgres

# Ver logs
docker-compose logs -f

# Detener todo
docker-compose down

# Detener y borrar volúmenes
docker-compose down -v

# Rebuild
docker-compose up --build
```

## 🔍 Debugging

### Ver Logs del Backend

```bash
cd backend

# Logs normales
cargo run

# Logs detallados
RUST_LOG=debug cargo run

# Logs muy detallados
RUST_LOG=trace cargo run

# Logs solo de tu app
RUST_LOG=rustflix_backend=debug cargo run
```

### Ver Logs del Frontend

```bash
cd frontend

# Vite ya muestra logs automáticamente
npm run dev

# Si quieres más detalle
DEBUG=vite:* npm run dev
```

### Ver Logs de PostgreSQL

```bash
# Logs en tiempo real
sudo journalctl -u postgresql -f

# Últimos 100 logs
sudo journalctl -u postgresql -n 100

# Logs de hoy
sudo journalctl -u postgresql --since today
```

## 🧪 Testing de API con curl

### Health Check

```bash
# Verificar que el backend está vivo
curl http://localhost:8000/health
```

### Registro de Usuario (cuando esté implementado)

```bash
curl -X POST http://localhost:8000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123",
    "display_name": "Test User"
  }'
```

### Login (cuando esté implementado)

```bash
curl -X POST http://localhost:8000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "password": "password123"
  }'
```

### Obtener Títulos (cuando esté implementado)

```bash
# Sin auth
curl http://localhost:8000/api/titles

# Con auth (usando token)
curl http://localhost:8000/api/titles \
  -H "Authorization: Bearer TU_TOKEN_JWT"
```

## 📊 Monitoreo

### Uso de Recursos

```bash
# Ver procesos de PostgreSQL
ps aux | grep postgres

# Ver uso de CPU/RAM del backend
ps aux | grep rustflix

# Ver puertos en uso
sudo netstat -tulpn | grep LISTEN

# Específicamente puerto 8000 y 5173
lsof -i :8000
lsof -i :5173
```

### Espacio en Disco

```bash
# Ver tamaño del proyecto
du -sh /home/tomas/retos/Mini-Netflix\ Rust

# Ver tamaño del target (compilados)
du -sh /home/tomas/retos/Mini-Netflix\ Rust/backend/target

# Ver tamaño de node_modules
du -sh /home/tomas/retos/Mini-Netflix\ Rust/frontend/node_modules
```

## 🔧 Utilidades

### Encontrar Archivos

```bash
# Buscar archivos .rs
find . -name "*.rs"

# Buscar archivos .tsx
find . -name "*.tsx"

# Buscar en contenido de archivos
grep -r "search_term" backend/src/

# Excluir target y node_modules
grep -r "search_term" . --exclude-dir={target,node_modules}
```

### Contar Líneas de Código

```bash
# Rust
find backend/src -name "*.rs" | xargs wc -l

# TypeScript
find frontend/src -name "*.ts" -o -name "*.tsx" | xargs wc -l

# SQL
find backend/migrations -name "*.sql" | xargs wc -l
```

## 🆘 Troubleshooting Rápido

### Backend no compila

```bash
cd backend
cargo clean
cargo build
```

### Frontend no inicia

```bash
cd frontend
rm -rf node_modules package-lock.json
npm install
npm run dev
```

### No puedo conectar a PostgreSQL

```bash
sudo systemctl restart postgresql
psql -U rustflix_user -d rustflix_db
```

### Puerto 8000 ya está en uso

```bash
# Matar proceso en puerto 8000
sudo lsof -t -i:8000 | xargs kill -9

# O cambiar puerto en backend/.env
SERVER_PORT=8001
```

### Puerto 5173 ya está en uso

```bash
# Matar proceso en puerto 5173
sudo lsof -t -i:5173 | xargs kill -9

# O usar otro puerto
npm run dev -- --port 3000
```

## 📝 Notas

- La mayoría de comandos asumen que estás en la raíz del proyecto
- Usa `Ctrl+C` para detener procesos en terminal
- Usa `Ctrl+D` para salir de psql o shells
- Los comandos de `sudo` pedirán tu contraseña

## 🔗 Ver También

- [QUICKSTART.md](./QUICKSTART.md) - Guía de inicio rápido
- [SETUP.md](./SETUP.md) - Setup completo
- [TROUBLESHOOTING.md](./TROUBLESHOOTING.md) - Solución de problemas
- [CURRENT_STATUS.md](./CURRENT_STATUS.md) - Estado del proyecto
