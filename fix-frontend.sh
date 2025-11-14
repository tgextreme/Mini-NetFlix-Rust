#!/bin/bash
cd frontend
echo "🧹 Limpiando cache de Node..."
rm -rf node_modules/.vite
rm -rf dist
echo "✓ Cache limpiado"
echo "🚀 Iniciando frontend..."
npm run dev
