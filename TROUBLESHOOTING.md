# 🔧 Solución de Problemas - RustFlix

Este documento contiene soluciones a problemas comunes que puedes encontrar durante la instalación y ejecución del proyecto.

---

## 📦 Problemas con Rust y Cargo

### Error: "rustc X.X.X is not supported"

**Problema:** Una dependencia requiere una versión específica de Rust.

**Solución:**
```bash
# Actualizar Rust a la última versión
rustup update

# Si eso no funciona, limpiar el caché de Cargo
cd backend
cargo clean
cargo update
cargo build
```

### Error: "failed to compile"

**Solución:**
```bash
cd backend
rm -rf target
cargo clean
cargo build --release
```

---

## 🐘 Problemas con PostgreSQL

### PostgreSQL no inicia

**Verificar estado:**
```bash
sudo systemctl status postgresql
```

**Reiniciar servicio:**
```bash
sudo systemctl restart postgresql
```

**Verificar logs:**
```bash
sudo journalctl -u postgresql -n 50
```

### Error: "connection refused" o "could not connect"

**Solución:**
1. Verificar que PostgreSQL esté corriendo:
```bash
sudo systemctl status postgresql
```

2. Verificar que el puerto 5432 esté abierto:
```bash
sudo netstat -tlnp | grep 5432
# o
sudo ss -tlnp | grep 5432
```

3. Verificar usuario y contraseña:
```bash
sudo -u postgres psql -c "\du"
```

### Recrear base de datos desde cero

```bash
# Conectarse como postgres
sudo -u postgres psql

# Dentro de psql:
DROP DATABASE IF EXISTS rustflix;
DROP USER IF EXISTS rustflix;
CREATE USER rustflix WITH PASSWORD 'rustflix';
CREATE DATABASE rustflix OWNER rustflix;
GRANT ALL PRIVILEGES ON DATABASE rustflix TO rustflix;
\q
```

---

## 🗄️ Problemas con Migraciones

### Error: "migration failed"

**Solución:**
```bash
cd backend

# Revertir todas las migraciones
sqlx migrate revert

# O recrear desde cero
psql -U rustflix -d rustflix -c "DROP SCHEMA public CASCADE; CREATE SCHEMA public;"

# Volver a aplicar migraciones
sqlx migrate run
```

### Error: "sqlx-data.json not found"

**Solución:**
```bash
cd backend

# Preparar queries en tiempo de compilación
cargo sqlx prepare

# O desactivar verificación offline (en Cargo.toml)
# sqlx = { version = "0.8", features = [...], default-features = false }
```

---

## 🌐 Problemas con el Frontend

### Error: "Cannot find module" o "Module not found"

**Solución:**
```bash
cd frontend
rm -rf node_modules package-lock.json
npm install
```

### Puerto 5173 ya en uso

**Solución:**
```bash
# Ver qué proceso usa el puerto
lsof -i :5173

# Matar el proceso (reemplazar PID)
kill -9 <PID>

# O usar otro puerto
cd frontend
npm run dev -- --port 3000
```

### Error de CORS en el navegador

**Verificar configuración del backend:**
El archivo `backend/src/app.rs` debe tener configurado CORS correctamente para `http://localhost:5173`.

---

## 🔐 Problemas con Autenticación

### JWT inválido o expirado

**Verificar que el secret en `.env` sea correcto:**
```bash
cat backend/.env | grep JWT_SECRET
```

**Regenerar secret si es necesario:**
```bash
openssl rand -base64 32
```

### Contraseña no funciona

Las contraseñas se hashean con Argon2. Si cambias datos directamente en la BD, debes hashear la contraseña correctamente.

---

## 🎬 Problemas con Reproducción de Video

### Video no se reproduce

**Verificar que el archivo existe:**
```bash
ls -la /media/movies/
```

**Verificar permisos:**
```bash
sudo chmod 644 /media/movies/*.mp4
```

**Formatos soportados:**
El reproductor HTML5 soporta: MP4, WebM, Ogg.

---

## 🔍 Comandos Útiles de Diagnóstico

### Verificar todo el estado del sistema

```bash
# Estado de PostgreSQL
sudo systemctl status postgresql

# Estado de la BD
psql -U rustflix -d rustflix -c "\dt"

# Versión de Rust
rustc --version

# Versión de Node
node --version

# Puertos en uso
sudo netstat -tlnp | grep -E ':(5432|3000|5173|8080)'
```

### Logs del backend

```bash
cd backend
RUST_LOG=debug cargo run
```

### Limpiar todo y empezar de cero

```bash
# Parar todo
pkill -f cargo
pkill -f node

# Limpiar backend
cd backend
cargo clean
rm -rf target

# Limpiar frontend
cd ../frontend
rm -rf node_modules dist

# Recrear BD
sudo -u postgres psql -c "DROP DATABASE IF EXISTS rustflix;"
sudo -u postgres psql -c "CREATE DATABASE rustflix OWNER rustflix;"

# Reinstalar todo
./install-no-docker.sh
```

---

## 📞 Obtener Ayuda

Si ninguna de estas soluciones funciona:

1. **Revisar los logs:** Siempre es el primer paso.
2. **Buscar el error específico:** Copia el mensaje de error completo y búscalo.
3. **Verificar versiones:** Asegúrate de tener versiones compatibles de todas las herramientas.
4. **Documentación oficial:**
   - [Rust Book](https://doc.rust-lang.org/book/)
   - [Axum Docs](https://docs.rs/axum/latest/axum/)
   - [PostgreSQL Docs](https://www.postgresql.org/docs/)
   - [React Docs](https://react.dev/)

---

## ✅ Checklist de Verificación

Antes de reportar un problema, verifica:

- [ ] PostgreSQL está corriendo: `sudo systemctl status postgresql`
- [ ] La base de datos existe: `psql -U rustflix -l`
- [ ] Las variables de entorno están configuradas: `cat backend/.env`
- [ ] Rust está actualizado: `rustup update`
- [ ] Las dependencias de Node están instaladas: `ls frontend/node_modules`
- [ ] No hay conflictos de puertos: `sudo netstat -tlnp | grep -E '5432|5173|8080'`
- [ ] Los permisos son correctos: `ls -la backend/ frontend/`

---

**Última actualización:** 14 de noviembre de 2025
