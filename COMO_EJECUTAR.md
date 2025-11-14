# 🚀 Cómo Ejecutar RustFlix

## ✅ Requisitos Previos

Antes de ejecutar, asegúrate de que:
- PostgreSQL está corriendo: `sudo systemctl status postgresql`
- La base de datos existe: `rustflix_db`
- Las migraciones se aplicaron correctamente

## 🎯 Opción 1: Scripts Automáticos (Recomendado)

### Necesitas 2 terminales abiertas:

**Terminal 1 - Backend:**
```bash
./start-backend.sh
```

**Terminal 2 - Frontend:**
```bash
./start-frontend.sh
```

## 🎯 Opción 2: Manual

### Terminal 1 - Backend (puerto 3000):
```bash
cd backend
cargo run
```

Deberías ver:
```
🚀 RustFlix backend iniciado en http://0.0.0.0:3000
```

### Terminal 2 - Frontend (puerto 5173):
```bash
cd frontend
npm run dev
```

Deberías ver:
```
  ➜  Local:   http://localhost:5173/
  ➜  Network: use --host to expose
```

## 🌐 Acceder a la Aplicación

Una vez ambos servicios estén corriendo:

1. **Frontend:** http://localhost:5173
2. **Backend API:** http://localhost:3000
3. **Health Check:** http://localhost:3000/health

## 🛠️ Comandos Útiles

### Verificar que todo está corriendo:

```bash
# Ver procesos de Rust
ps aux | grep rustflix

# Ver procesos de Node
ps aux | grep vite

# Verificar puertos
netstat -tulpn | grep -E '3000|5173'
```

### Detener los servicios:

- En cada terminal presiona `Ctrl+C`

### Reiniciar PostgreSQL si es necesario:

```bash
sudo systemctl restart postgresql
sudo systemctl status postgresql
```

### Ver logs de PostgreSQL:

```bash
sudo journalctl -u postgresql -f
```

## 🐛 Solución de Problemas

### Backend no inicia:

1. **Verificar que PostgreSQL está corriendo:**
   ```bash
   sudo systemctl status postgresql
   ```

2. **Verificar archivo .env:**
   ```bash
   cat backend/.env
   ```
   
   Debe contener:
   ```
   DATABASE_URL=postgres://rustflix_user:rustflix_pass@localhost/rustflix_db
   JWT_SECRET=tu_secreto_super_seguro_aqui_cambialo_en_produccion
   JWT_EXPIRATION_HOURS=24
   ```

3. **Verificar conexión a la base de datos:**
   ```bash
   psql -U rustflix_user -d rustflix_db -h localhost
   # Password: rustflix_pass
   ```

### Frontend no inicia:

1. **Verificar que las dependencias están instaladas:**
   ```bash
   cd frontend
   ls node_modules
   ```
   
   Si no hay carpeta `node_modules`:
   ```bash
   npm install
   ```

2. **Limpiar caché y reinstalar:**
   ```bash
   rm -rf node_modules package-lock.json
   npm install
   ```

### Puerto ocupado:

Si el puerto 3000 o 5173 está ocupado:

```bash
# Ver qué proceso usa el puerto
sudo lsof -i :3000
sudo lsof -i :5173

# Matar el proceso (reemplaza PID con el número que aparece)
kill -9 PID
```

## 📝 Próximos Pasos

Una vez que ambos servicios estén corriendo:

1. **Prueba el health check:**
   ```bash
   curl http://localhost:3000/health
   ```
   
   Deberías ver: `{"status":"ok"}`

2. **Abre el frontend en tu navegador:**
   http://localhost:5173

3. **Continúa con la Sesión 3** del README.md para implementar autenticación (registro/login)

## 🎨 Vista previa de lo que deberías ver:

### Terminal Backend:
```
🚀 RustFlix backend iniciado en http://0.0.0.0:3000
```

### Terminal Frontend:
```
  VITE v5.x.x  ready in xxx ms

  ➜  Local:   http://localhost:5173/
  ➜  Network: use --host to expose
  ➜  press h + enter to show help
```

### Navegador:
- Página de inicio de RustFlix con el mensaje "Bienvenido a RustFlix"

---

## 🔄 Workflow de Desarrollo

1. **Hacer cambios en el backend:** El servidor se recargará automáticamente con `cargo watch` (opcional)
2. **Hacer cambios en el frontend:** Vite recarga automáticamente en caliente (HMR)
3. **Hacer cambios en la base de datos:** Crear nueva migración y ejecutar `sqlx migrate run`

---

¡Listo! Tu proyecto RustFlix está corriendo 🎉
