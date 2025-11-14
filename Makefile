# Makefile para RustFlix
# Facilita comandos comunes de desarrollo

.PHONY: help install start-backend start-frontend dev test clean db-reset

# Comando por defecto
help:
	@echo "🎬 RustFlix - Comandos disponibles:"
	@echo ""
	@echo "  make install        - Instalar todo (sin Docker)"
	@echo "  make dev           - Iniciar backend y frontend en modo dev"
	@echo "  make start-backend - Solo iniciar backend"
	@echo "  make start-frontend- Solo iniciar frontend"
	@echo "  make test          - Ejecutar tests"
	@echo "  make clean         - Limpiar builds"
	@echo "  make db-reset      - Resetear base de datos"
	@echo ""

# Instalar todo
install:
	@echo "🔧 Instalando RustFlix..."
	@./install-no-docker.sh

# Iniciar backend
start-backend:
	@echo "🚀 Iniciando backend..."
	cd backend && cargo run

# Iniciar frontend
start-frontend:
	@echo "🎨 Iniciando frontend..."
	cd frontend && npm run dev

# Modo desarrollo (requiere tmux o terminales separadas)
dev:
	@echo "Para desarrollo, abre dos terminales:"
	@echo "Terminal 1: make start-backend"
	@echo "Terminal 2: make start-frontend"

# Ejecutar tests
test:
	@echo "🧪 Ejecutando tests del backend..."
	cd backend && cargo test
	@echo "🧪 Ejecutando tests del frontend..."
	cd frontend && npm run test

# Limpiar builds
clean:
	@echo "🧹 Limpiando builds..."
	cd backend && cargo clean
	cd frontend && rm -rf node_modules dist

# Resetear base de datos
db-reset:
	@echo "⚠️  ADVERTENCIA: Esto borrará todos los datos!"
	@read -p "¿Estás seguro? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		sudo -u postgres psql -c "DROP DATABASE IF EXISTS rustflix;"; \
		sudo -u postgres psql -c "CREATE DATABASE rustflix OWNER rustflix;"; \
		echo "✓ Base de datos reseteada"; \
		echo "Las migraciones se ejecutarán automáticamente al iniciar el backend"; \
	fi

# Build para producción
build:
	@echo "📦 Compilando para producción..."
	cd backend && cargo build --release
	cd frontend && npm run build
	@echo "✓ Build completado"
	@echo "  Backend: ./backend/target/release/rustflix-backend"
	@echo "  Frontend: ./frontend/dist/"
