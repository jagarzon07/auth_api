# Docker Setup - NestJS Auth con H2 Database

Este proyecto incluye configuración completa de Docker para ejecutar la aplicación NestJS con base de datos H2 (usando sql.js).

## 📋 Requisitos Previos

- Docker instalado (versión 20.10 o superior)
- Docker Compose instalado (versión 2.0 o superior)

## 🚀 Inicio Rápido

### Configuración Inicial (IMPORTANTE)

Antes de ejecutar el proyecto, **debes configurar las variables de entorno**:

```bash
# 1. Copiar el archivo de ejemplo
cp .env.docker.example .env.docker

# 2. Editar .env.docker y configurar tus secrets
# IMPORTANTE: Cambia JWT_SECRET y REFRESH_TOKEN_SECRET por valores seguros
nano .env.docker

# 3. Generar secrets seguros (opcional pero recomendado)
openssl rand -base64 32  # Usa este valor para JWT_SECRET
openssl rand -base64 32  # Usa este valor para REFRESH_TOKEN_SECRET
```

### Opción 1: Usando Docker Compose (Recomendado)

```bash
# Construir y levantar el contenedor con variables de entorno
docker-compose --env-file .env.docker up -d

# Ver logs
docker-compose logs -f

# Detener el contenedor
docker-compose down

# Detener y eliminar volúmenes (elimina la BD)
docker-compose down -v
```

### Opción 2: Usando Docker directamente

```bash
# Construir la imagen
docker build -t nestjs-auth-h2 .

# Crear volumen para persistencia de datos
docker volume create h2-data

# IMPORTANTE: Genera tus propios secrets antes de ejecutar
# openssl rand -base64 32

# Ejecutar el contenedor (REEMPLAZA los valores de JWT_SECRET y REFRESH_TOKEN_SECRET)
docker run -d \
  --name nestjs-auth \
  -p 3000:3000 \
  -v h2-data:/app/data \
  -e NODE_ENV=production \
  -e JWT_SECRET=TU_SECRET_AQUI_GENERADO_CON_OPENSSL \
  -e REFRESH_TOKEN_SECRET=TU_OTRO_SECRET_AQUI_GENERADO_CON_OPENSSL \
  -e JWT_EXPIRATION=15m \
  -e REFRESH_TOKEN_EXPIRATION=7d \
  -e CORS_ORIGIN=http://localhost:3000 \
  nestjs-auth-h2

# Ver logs
docker logs -f nestjs-auth

# Detener el contenedor
docker stop nestjs-auth

# Eliminar el contenedor
docker rm nestjs-auth
```

## 🔧 Configuración

### Variables de Entorno

Configura las siguientes variables de entorno en el archivo `.env.docker`:

| Variable | Descripción | Requerida | Valor por Defecto |
|----------|-------------|-----------|-------------------|
| `NODE_ENV` | Entorno de ejecución | No | `production` |
| `PORT` | Puerto de la aplicación | No | `3000` |
| `DB_PATH` | Ruta de la base de datos H2 | No | `/app/data/database` |
| `JWT_SECRET` | **Secret para JWT tokens** | **SÍ** | ❌ Sin valor por defecto |
| `JWT_EXPIRATION` | Tiempo de expiración JWT | No | `15m` |
| `REFRESH_TOKEN_SECRET` | **Secret para refresh tokens** | **SÍ** | ❌ Sin valor por defecto |
| `REFRESH_TOKEN_EXPIRATION` | Tiempo de expiración refresh token | No | `7d` |
| `CORS_ORIGIN` | Origen permitido para CORS | No | `http://localhost:3000` |

⚠️ **IMPORTANTE**: `JWT_SECRET` y `REFRESH_TOKEN_SECRET` son **obligatorios**. La aplicación no iniciará sin ellos.

### Persistencia de Datos

La base de datos H2 se almacena en un volumen Docker llamado `h2-data`, lo que garantiza que:
- Los datos persisten entre reinicios del contenedor
- Los datos no se pierden al actualizar la imagen
- Se puede hacer backup del volumen

## 📦 Estructura del Dockerfile

El Dockerfile utiliza un build multi-stage:

1. **Stage 1 (Builder)**: Compila la aplicación TypeScript
2. **Stage 2 (Production)**: Crea una imagen optimizada solo con dependencias de producción

### Características:

- ✅ Imagen base Alpine (ligera)
- ✅ Build multi-stage para optimizar tamaño
- ✅ Usuario no-root para seguridad
- ✅ Dumb-init para manejo correcto de señales
- ✅ Health check configurado
- ✅ Volumen persistente para la BD

## 🔍 Comandos Útiles

### Inspeccionar el contenedor

```bash
# Entrar al contenedor
docker exec -it nestjs-auth sh

# Ver uso de recursos
docker stats nestjs-auth

# Inspeccionar el volumen
docker volume inspect h2-data
```

### Backup de la Base de Datos

```bash
# Crear backup del volumen
docker run --rm -v h2-data:/data -v $(pwd):/backup alpine tar czf /backup/h2-backup.tar.gz -C /data .

# Restaurar backup
docker run --rm -v h2-data:/data -v $(pwd):/backup alpine sh -c "cd /data && tar xzf /backup/h2-backup.tar.gz"
```

### Reconstruir la imagen

```bash
# Reconstruir sin caché
docker-compose build --no-cache

# Reconstruir y reiniciar
docker-compose up -d --build
```

## 🧪 Verificar la Instalación

Una vez que el contenedor esté corriendo:

```bash
# Verificar que la aplicación responde
curl http://localhost:3000

# Verificar health check
docker inspect --format='{{json .State.Health}}' nestjs-auth | jq
```

## 📝 Usuario por Defecto

Al iniciar la aplicación por primera vez, se crea un usuario por defecto:

- **Username**: `admin`
- **Password**: `123456`

## 🐛 Troubleshooting

### El contenedor no inicia

```bash
# Ver logs detallados
docker-compose logs -f auth-api

# Verificar que el puerto 3000 no esté en uso
lsof -i :3000
```

### Problemas de permisos

```bash
# Verificar permisos del volumen
docker exec -it nestjs-auth ls -la /app/data

# Recrear el volumen
docker-compose down -v
docker-compose up -d
```

### Limpiar todo y empezar de nuevo

```bash
# Detener y eliminar todo
docker-compose down -v
docker system prune -a

# Volver a construir
docker-compose up -d --build
```

## 🔒 Seguridad en Producción

**IMPORTANTE**: Antes de desplegar en producción:

1. ✅ **Generar secrets seguros**: Usa `openssl rand -base64 32` para `JWT_SECRET` y `REFRESH_TOKEN_SECRET`
2. ✅ **Proteger .env.docker**: Nunca commitear este archivo al repositorio (ya está en .gitignore)
3. ✅ **Usar Docker Secrets**: En producción, considera usar Docker Swarm secrets o Kubernetes secrets
4. ✅ **Configurar CORS_ORIGIN**: Cambiar a tu dominio real en producción
5. ✅ **Implementar rate limiting**: Proteger endpoints de autenticación
6. ✅ **Usar HTTPS**: Configurar un reverse proxy (nginx) con certificados SSL
7. ✅ **Backups automáticos**: Configurar backups del volumen `h2-data`
8. ✅ **Rotar secrets**: Cambiar los secrets periódicamente

### Ejemplo con Docker Secrets (Docker Swarm)

```bash
# Crear secrets
echo "tu-jwt-secret-super-seguro" | docker secret create jwt_secret -
echo "tu-refresh-token-secret-super-seguro" | docker secret create refresh_token_secret -

# Modificar docker-compose.yml para usar secrets
# secrets:
#   - jwt_secret
#   - refresh_token_secret
```

## 📚 Recursos Adicionales

- [Documentación de Docker](https://docs.docker.com/)
- [Documentación de NestJS](https://docs.nestjs.com/)
- [TypeORM con sql.js](https://typeorm.io/#/connection-options/sqljs-connection-options)
