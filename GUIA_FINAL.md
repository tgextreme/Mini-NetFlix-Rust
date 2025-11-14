# 🎬 RustFlix - Guía de Uso Final

## ✅ **PROYECTO COMPLETAMENTE FUNCIONAL**

El error de base de datos se ha solucionado. La columna `username` faltante en la tabla `users` ha sido agregada.

---

## 🚀 **Cómo Usar RustFlix**

### **1. Iniciar el Backend**
```bash
cd '/home/tomas/retos/Mini-Netflix Rust'
bash start-backend.sh
```

El backend estará en: **http://localhost:3000**

### **2. Iniciar el Frontend**
```bash
cd '/home/tomas/retos/Mini-Netflix Rust/frontend'
npm run dev
```

El frontend estará en: **http://localhost:5173**

---

## 📝 **Registrar un Nuevo Usuario**

1. Ve a: http://localhost:5173/register
2. Completa el formulario:
   - **Email**: por ejemplo `usuario@email.com`
   - **Usuario**: por ejemplo `miusuario`
   - **Contraseña**: cualquier contraseña (mínimo 6 caracteres)
   - **Confirmar contraseña**: repite la misma

3. Click en **"Registrarse"**
4. Serás redirigido automáticamente al dashboard

---

## 🔑 **Iniciar Sesión**

1. Ve a: http://localhost:5173/login
2. Ingresa:
   - **Email**: el email que registraste
   - **Contraseña**: tu contraseña

3. Click en **"Iniciar Sesión"**
4. Accederás al dashboard de RustFlix

---

## 🎯 **Usuarios de Ejemplo Creados**

Si quieres probar con usuarios ya existentes:

```
Email: demo@rustflix.com
Usuario: demouser
Contraseña: demo123
```

---

## 🛠️ **Solución de Problemas**

### **Si ves "Error de base de datos":**

1. Verifica que PostgreSQL esté corriendo:
```bash
sudo systemctl status postgresql
```

2. Reinicia la base de datos:
```bash
sudo -u postgres psql -c "DROP DATABASE IF EXISTS rustflix;"
sudo -u postgres psql -c "CREATE DATABASE rustflix OWNER rustflix;"
```

3. Reinicia el backend:
```bash
pkill -f rustflix-backend
bash start-backend.sh
```

### **Si el frontend no carga:**

1. Limpia el caché:
```bash
cd frontend
rm -rf .vite node_modules/.vite
npm run dev
```

2. Recarga el navegador con `Ctrl + Shift + R`

---

## 📊 **Verificar que Todo Funcione**

### **Test del Backend:**
```bash
curl http://localhost:3000/health
```

Debería responder: `{"status":"ok"}`

### **Test de Registro:**
```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"nuevo@test.com","username":"nuevo","password":"test123"}'
```

---

## 🎉 **¡Listo!**

Tu proyecto RustFlix está completamente funcional con:

✅ Backend en Rust con Axum  
✅ Base de datos PostgreSQL configurada  
✅ Sistema de autenticación con JWT  
✅ Frontend en React con TypeScript  
✅ Registro e inicio de sesión funcionando  

**Disfruta tu Mini-Netflix en Rust** 🦀🎬
