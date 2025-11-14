#!/bin/bash

echo "🚀 Iniciando frontend RustFlix con cache limpio..."

# Cambiar al directorio del frontend
cd "$(dirname "$0")/frontend"

# Matar procesos de Vite existentes
pkill -f "vite" 2>/dev/null || true

# Limpiar cachés
echo "🧹 Limpiando cachés..."
rm -rf .vite node_modules/.vite dist 2>/dev/null || true

# Esperar un momento
sleep 2

# Iniciar el servidor
echo "🔄 Iniciando servidor de desarrollo..."
npm run dev

echo "✅ Frontend iniciado en http://localhost:5173"
