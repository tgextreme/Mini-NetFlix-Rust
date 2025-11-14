# 🔐 Testing de Autenticación - RustFlix

## ✅ Endpoints Implementados

1. **POST /api/auth/register** - Registrar nuevo usuario
2. **POST /api/auth/login** - Iniciar sesión
3. **GET /api/auth/me** - Obtener usuario actual (requiere token)

---

## 🧪 Probar con cURL

### 1. Registrar un nuevo usuario

```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "tomas@rustflix.com",
    "username": "tomas",
    "password": "miPassword123"
  }'
```

**Respuesta esperada:**
```json
{
  "user": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "email": "tomas@rustflix.com",
    "username": "tomas",
    "created_at": "2025-11-14T21:00:00Z"
  },
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### 2. Iniciar sesión

```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "tomas@rustflix.com",
    "password": "miPassword123"
  }'
```

**Respuesta esperada:** (igual que register)
```json
{
  "user": {...},
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### 3. Obtener perfil (con token)

```bash
# Reemplaza YOUR_JWT_TOKEN con el token que recibiste
curl -X GET http://localhost:3000/api/auth/me \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

---

## 🧪 Probar con Postman / Insomnia

### Collection para importar:

```json
{
  "name": "RustFlix API",
  "requests": [
    {
      "name": "Register",
      "method": "POST",
      "url": "http://localhost:3000/api/auth/register",
      "headers": {
        "Content-Type": "application/json"
      },
      "body": {
        "email": "user@example.com",
        "username": "usuario",
        "password": "password123"
      }
    },
    {
      "name": "Login",
      "method": "POST",
      "url": "http://localhost:3000/api/auth/login",
      "headers": {
        "Content-Type": "application/json"
      },
      "body": {
        "email": "user@example.com",
        "password": "password123"
      }
    }
  ]
}
```

---

## 📝 Usuarios de Prueba

Puedes crear estos usuarios para testing:

```bash
# Usuario 1
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email": "admin@rustflix.com", "username": "admin", "password": "Admin123!"}'

# Usuario 2
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email": "user@rustflix.com", "username": "user", "password": "User123!"}'

# Usuario 3
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type": application/json" \
  -d '{"email": "test@rustflix.com", "username": "test", "password": "Test123!"}'
```

---

## ⚠️ Errores Comunes

### 400 Bad Request
```json
{"error": "Email, username y password son requeridos"}
```
**Solución:** Asegúrate de enviar todos los campos requeridos.

### 409 Conflict
```json
{"error": "El email o username ya está registrado"}
```
**Solución:** Usa un email/username diferente.

### 401 Unauthorized
```json
{"error": "Credenciales inválidas"}
```
**Solución:** Verifica que el email y password sean correctos.

---

## 🎯 Siguiente Paso

Una vez que tengas usuarios creados, puedes:

1. **Ver usuarios en la base de datos:**
   ```bash
   psql -U rustflix_user -d rustflix_db -h localhost
   # Password: rustflix_pass
   
   SELECT id, email, username, created_at FROM users;
   ```

2. **Implementar el frontend** para login/registro con formularios HTML

3. **Agregar middleware de autenticación** para proteger rutas

---

## 🔒 Seguridad

- ✅ Contraseñas hasheadas con Argon2
- ✅ JWT con expiración de 24 horas
- ✅ Secret configurable vía variable de entorno
- ⚠️ CORS abierto (solo para desarrollo, cambiar en producción)

---

¡Listo para probar! 🚀
