#!/bin/bash

# Script para iniciar todos los servicios de RustFlix

set -e

# Colores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}🎬 Iniciando RustFlix...${NC}"
echo ""

# Verificar que PostgreSQL está corriendo
if ! docker-compose ps | grep -q "postgres.*Up"; then
    echo -e "${YELLOW}PostgreSQL no está corriendo. Iniciando...${NC}"
    docker-compose up -d
    sleep 3
fi

echo -e "${GREEN}✓ PostgreSQL está corriendo${NC}"
echo ""
echo "Abre dos terminales y ejecuta:"
echo ""
echo -e "${YELLOW}Terminal 1 (Backend):${NC}"
echo "  cd backend && cargo run"
echo ""
echo -e "${YELLOW}Terminal 2 (Frontend):${NC}"
echo "  cd frontend && npm run dev"
echo ""
echo "O ejecuta estos comandos en terminales separadas:"
echo ""

# Opción para iniciar en background
read -p "¿Quieres iniciar el backend en esta terminal? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    cd backend
    cargo run
fi
