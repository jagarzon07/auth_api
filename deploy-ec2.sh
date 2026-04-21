#!/bin/bash

# Script de despliegue automatizado para EC2
# Uso: ./deploy-ec2.sh

set -e

echo "🚀 Iniciando despliegue en EC2..."
echo "=================================="
echo ""

# Colores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Función para imprimir mensajes
print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Verificar que estamos en el directorio correcto
if [ ! -f "package.json" ]; then
    print_error "Error: package.json no encontrado. Ejecuta este script desde la raíz del proyecto."
    exit 1
fi

# Verificar Node.js
echo "📦 Verificando Node.js..."
if ! command -v node &> /dev/null; then
    print_error "Node.js no está instalado"
    echo "Instala Node.js 20.x con:"
    echo "curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -"
    echo "sudo apt install -y nodejs"
    exit 1
fi

NODE_VERSION=$(node --version)
print_success "Node.js instalado: $NODE_VERSION"

# Verificar npm
if ! command -v npm &> /dev/null; then
    print_error "npm no está instalado"
    exit 1
fi

NPM_VERSION=$(npm --version)
print_success "npm instalado: $NPM_VERSION"

# Verificar archivo .env
echo ""
echo "🔐 Verificando variables de entorno..."
if [ ! -f ".env" ]; then
    print_warning "Archivo .env no encontrado"
    echo "¿Deseas crear uno ahora? (s/n)"
    read -r response
    if [[ "$response" =~ ^[Ss]$ ]]; then
        if [ -f "setup-env.sh" ]; then
            ./setup-env.sh
        else
            print_error "setup-env.sh no encontrado"
            echo "Crea manualmente el archivo .env con las variables necesarias"
            exit 1
        fi
    else
        print_error "El archivo .env es requerido para continuar"
        exit 1
    fi
fi

# Verificar que existen las variables requeridas
if ! grep -q "JWT_SECRET" .env || ! grep -q "REFRESH_TOKEN_SECRET" .env; then
    print_error "Faltan variables requeridas en .env (JWT_SECRET, REFRESH_TOKEN_SECRET)"
    exit 1
fi

print_success "Archivo .env configurado"

# Instalar dependencias
echo ""
echo "📥 Instalando dependencias..."
npm install
print_success "Dependencias instaladas"

# Compilar proyecto
echo ""
echo "🔨 Compilando proyecto TypeScript..."
npm run build
print_success "Proyecto compilado exitosamente"

# Verificar que dist/ existe
if [ ! -d "dist" ]; then
    print_error "Error: Directorio dist/ no fue creado"
    exit 1
fi

# Verificar PM2
echo ""
echo "🔍 Verificando PM2..."
if ! command -v pm2 &> /dev/null; then
    print_warning "PM2 no está instalado"
    echo "¿Deseas instalar PM2 globalmente? (s/n)"
    read -r response
    if [[ "$response" =~ ^[Ss]$ ]]; then
        sudo npm install -g pm2
        print_success "PM2 instalado"
    else
        print_warning "Continuando sin PM2. Usa 'npm run start:prod' para ejecutar"
        echo ""
        echo "🎉 Despliegue completado!"
        echo ""
        echo "Para iniciar la aplicación:"
        echo "  npm run start:prod"
        exit 0
    fi
fi

# Detener proceso anterior si existe
echo ""
echo "🔄 Gestionando proceso PM2..."
if pm2 list | grep -q "auth-api"; then
    print_warning "Proceso auth-api existente encontrado. Reiniciando..."
    pm2 restart auth-api
    print_success "Aplicación reiniciada"
else
    print_warning "Iniciando nueva instancia..."
    pm2 start dist/main.js --name auth-api
    print_success "Aplicación iniciada"
fi

# Guardar configuración PM2
pm2 save

# Mostrar información
echo ""
echo "📊 Estado de la aplicación:"
pm2 list

echo ""
echo "🎉 ¡Despliegue completado exitosamente!"
echo ""
echo "📝 Comandos útiles:"
echo "  pm2 logs auth-api       - Ver logs en tiempo real"
echo "  pm2 monit               - Monitor interactivo"
echo "  pm2 restart auth-api    - Reiniciar aplicación"
echo "  pm2 stop auth-api       - Detener aplicación"
echo ""

# Verificar que la aplicación responde
echo "🧪 Verificando que la aplicación responde..."
sleep 3

if curl -s http://localhost:3000 > /dev/null; then
    print_success "Aplicación respondiendo correctamente en http://localhost:3000"
else
    print_warning "La aplicación no responde aún. Verifica los logs con: pm2 logs auth-api"
fi

echo ""
echo "✅ Usuario por defecto: admin / 123456"
echo ""
