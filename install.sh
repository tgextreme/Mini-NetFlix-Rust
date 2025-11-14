#!/bin/bash

# Script de instalación automática para RustFlix
# Este script configura todo el proyecto desde cero

set -e  # Salir si hay algún error

echo "🎬 Instalando RustFlix..."
echo ""

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Función para imprimir con color
print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${YELLOW}ℹ${NC} $1"
}

# Verificar que estamos en el directorio correcto
if [ ! -f "docker-compose.yml" ]; then
    print_error "Este script debe ejecutarse desde la raíz del proyecto"
    exit 1
fi

# 1. Verificar Docker
print_info "Verificando Docker..."
if ! command -v docker &> /dev/null; then
    print_error "Docker no está instalado. Por favor, instala Docker primero."
    exit 1
fi
if ! command -v docker-compose &> /dev/null; then
    print_error "Docker Compose no está instalado. Por favor, instala Docker Compose primero."
    exit 1
fi
print_success "Docker está instalado"

# 2. Verificar Rust
print_info "Verificando Rust..."
if ! command -v cargo &> /dev/null; then
    print_error "Rust no está instalado. Instalando Rust..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
fi
print_success "Rust está instalado ($(rustc --version))"

# 3. Verificar Node.js
print_info "Verificando Node.js..."
if ! command -v node &> /dev/null; then
    print_error "Node.js no está instalado. Por favor, instala Node.js 18+ primero."
    exit 1
fi
print_success "Node.js está instalado ($(node --version))"

# 4. Levantar PostgreSQL
print_info "Levantando PostgreSQL con Docker..."
docker-compose down -v 2>/dev/null || true
docker-compose up -d

# Esperar a que PostgreSQL esté listo
print_info "Esperando a que PostgreSQL esté listo..."
sleep 5

for i in {1..30}; do
    if docker-compose exec -T postgres pg_isready -U rustflix &> /dev/null; then
        print_success "PostgreSQL está listo"
        break
    fi
    if [ $i -eq 30 ]; then
        print_error "PostgreSQL no respondió a tiempo"
        exit 1
    fi
    sleep 1
done

# 5. Configurar backend
print_info "Configurando backend..."
cd backend

if [ ! -f ".env" ]; then
    cp .env.example .env
    print_success "Archivo .env creado"
fi

print_info "Compilando backend (esto puede tardar un poco la primera vez)..."
cargo build
print_success "Backend compilado correctamente"

cd ..

# 6. Configurar frontend
print_info "Configurando frontend..."
cd frontend

print_info "Instalando dependencias de Node.js..."
npm install
print_success "Dependencias instaladas"

cd ..

# 7. Resumen final
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
print_success "¡Instalación completada!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Para iniciar el proyecto:"
echo ""
echo "Terminal 1 (Backend):"
echo "  cd backend && cargo run"
echo ""
echo "Terminal 2 (Frontend):"
echo "  cd frontend && npm run dev"
echo ""
echo "Luego abre tu navegador en: http://localhost:5173"
echo ""
print_info "PostgreSQL está corriendo en: localhost:5432"
print_info "Para detener PostgreSQL: docker-compose down"
echo ""
