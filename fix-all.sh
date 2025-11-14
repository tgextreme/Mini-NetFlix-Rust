#!/bin/bash

echo "🧹 Limpiando y arreglando el proyecto RustFlix..."
echo ""

# Detener procesos existentes
echo "⏹️  Deteniendo procesos..."
pkill -f "cargo run" 2>/dev/null
pkill -f "vite" 2>/dev/null
pkill -f "npm" 2>/dev/null

# Backend
echo ""
echo "🦀 Limpiando backend..."
cd backend
cargo clean
echo "✓ Backend limpio"

# Frontend
echo ""
echo "⚛️  Limpiando frontend..."
cd ../frontend
rm -rf node_modules package-lock.json dist .vite
npm install
echo "✓ Frontend limpio e instalado"

cd ..

echo ""
echo "✅ Proyecto limpio y listo!"
echo ""
echo "📝 Próximos pasos:"
echo "1. Terminal 1: bash start-backend.sh"
echo "2. Terminal 2: bash start-frontend.sh"
echo "3. Abre http://localhost:5173/login"
echo ""
