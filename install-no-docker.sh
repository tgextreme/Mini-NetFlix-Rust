#!/bin/bash

# Script de instalación para RustFlix SIN Docker
# Instala PostgreSQL directamente en el sistema

set -e

echo "🎬 Instalando RustFlix (sin Docker)..."
echo ""

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_success() { echo -e "${GREEN}✓${NC} $1"; }
print_error() { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${YELLOW}ℹ${NC} $1"; }

# 1. Verificar Rust
print_info "Verificando Rust..."
if ! command -v cargo &> /dev/null; then
    print_error "Rust no está instalado. Instalando Rust..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
fi
print_success "Rust está instalado ($(rustc --version))"

# 2. Verificar Node.js
print_info "Verificando Node.js..."
if ! command -v node &> /dev/null; then
    print_error "Node.js no está instalado."
    print_info "Instalando Node.js..."
    
    # Intentar instalar Node.js usando nvm si está disponible
    if command -v nvm &> /dev/null; then
        nvm install 18
        nvm use 18
    else
        print_error "Por favor, instala Node.js 18+ manualmente desde https://nodejs.org/"
        exit 1
    fi
fi
print_success "Node.js está instalado ($(node --version))"

# 3. Instalar PostgreSQL
print_info "Verificando PostgreSQL..."
if ! command -v psql &> /dev/null; then
    print_info "PostgreSQL no está instalado. Instalando..."
    
    # Detectar distribución de Linux
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        OS=$ID
    fi
    
    case "$OS" in
        ubuntu|debian|linuxmint)
            sudo apt update
            sudo apt install -y postgresql postgresql-contrib
            ;;
        fedora)
            sudo dnf install -y postgresql-server postgresql-contrib
            sudo postgresql-setup --initdb
            ;;
        arch|manjaro)
            sudo pacman -S --noconfirm postgresql
            sudo -u postgres initdb -D /var/lib/postgres/data
            ;;
        *)
            print_error "Distribución no soportada automáticamente. Instala PostgreSQL manualmente."
            exit 1
            ;;
    esac
fi
print_success "PostgreSQL instalado"

# 4. Iniciar PostgreSQL
print_info "Iniciando servicio PostgreSQL..."
if systemctl is-active --quiet postgresql; then
    print_success "PostgreSQL ya está corriendo"
else
    sudo systemctl start postgresql
    sudo systemctl enable postgresql
    print_success "PostgreSQL iniciado"
fi

# 5. Crear usuario y base de datos
print_info "Configurando base de datos..."

# Intentar crear el usuario y la base de datos
sudo -u postgres psql -tc "SELECT 1 FROM pg_user WHERE usename = 'rustflix'" | grep -q 1 || \
    sudo -u postgres psql -c "CREATE USER rustflix WITH PASSWORD 'rustflix';"

sudo -u postgres psql -tc "SELECT 1 FROM pg_database WHERE datname = 'rustflix'" | grep -q 1 || \
    sudo -u postgres psql -c "CREATE DATABASE rustflix OWNER rustflix;"

sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE rustflix TO rustflix;"

print_success "Base de datos configurada"

# 6. Configurar backend
print_info "Configurando backend..."
cd backend

if [ ! -f ".env" ]; then
    cp .env.example .env
    print_success "Archivo .env creado"
fi

print_info "Compilando backend (puede tardar varios minutos la primera vez)..."
cargo build --release
print_success "Backend compilado"

cd ..

# 7. Configurar frontend
print_info "Configurando frontend..."
cd frontend

print_info "Instalando dependencias de Node.js..."
npm install
print_success "Dependencias instaladas"

cd ..

# Resumen
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
print_success "¡Instalación completada!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "PostgreSQL está corriendo como servicio del sistema"
echo ""
echo "Para iniciar el proyecto, abre DOS terminales:"
echo ""
echo -e "${YELLOW}Terminal 1 - Backend:${NC}"
echo "  cd backend"
echo "  cargo run --release"
echo ""
echo -e "${YELLOW}Terminal 2 - Frontend:${NC}"
echo "  cd frontend"
echo "  npm run dev"
echo ""
echo "Luego abre: http://localhost:5173"
echo ""
print_info "Para detener PostgreSQL: sudo systemctl stop postgresql"
echo ""
