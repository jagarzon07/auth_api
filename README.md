# NestJS Authentication System

Sistema de autenticación robusto con JWT, refresh tokens y soporte para Nginx `auth_request`.

## 🚀 Características

- ✅ Autenticación JWT con access tokens (15 minutos)
- ✅ Refresh tokens (7 días)
- ✅ Logout con invalidación de tokens
- ✅ Endpoint de validación para Nginx `auth_request`
- ✅ Base de datos SQLite (en memoria)
- ✅ Contraseñas hasheadas con bcrypt
- ✅ Cookies seguras (httpOnly, secure, sameSite)
- ✅ Arquitectura limpia con DTOs y Mappers
- ✅ Usuario por defecto creado automáticamente
- ✅ Alineado con OWASP

## 📋 Requisitos

- **Node.js 12.22.12** (compatible con 12.x)
- npm >= 6.x

⚠️ **Nota**: Este proyecto está configurado específicamente para Node.js 12.22.12. Ver [NODE12_COMPATIBILITY.md](NODE12_COMPATIBILITY.md) para más detalles.

## 🔧 Instalación

```bash
# Instalar dependencias
npm install

# IMPORTANTE: Configurar variables de entorno (REQUERIDO)
# Opción 1: Script automático (recomendado)
./setup-env.sh

# Opción 2: Manual
cp .env.example .env
# Editar .env y configurar JWT_SECRET y REFRESH_TOKEN_SECRET
```

⚠️ **IMPORTANTE**: Las variables `JWT_SECRET` y `REFRESH_TOKEN_SECRET` son **obligatorias**. La aplicación no iniciará sin ellas.

## ▶️ Ejecución

### Desarrollo Local

```bash
# Asegúrate de tener configurado .env con los secrets
npm run start:dev
```

### Producción con Docker

```bash
# Configurar variables de entorno para Docker
cp .env.docker.example .env.docker
# Editar .env.docker con secrets seguros

# Levantar con Docker Compose
docker-compose --env-file .env.docker up -d
```

La aplicación se ejecutará en `http://localhost:3000`

📚 **Documentación adicional:**
- [DOCKER_README.md](DOCKER_README.md) - Guía completa de Docker
- [SECURITY.md](SECURITY.md) - Mejores prácticas de seguridad

## 👤 Usuario por Defecto

Al iniciar la aplicación, se crea automáticamente:

- **Username:** `admin`
- **Password:** `123456`

## 📡 Endpoints

### 1. Login
```http
POST /login
Content-Type: application/json

{
  "username": "admin",
  "password": "123456"
}
```

**Respuesta:**
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "name": "Administrator",
    "username": "admin",
    "createdAt": "2026-04-15T21:00:00.000Z",
    "updatedAt": "2026-04-15T21:00:00.000Z"
  }
}
```

### 2. Refresh Token
```http
POST /refresh
Content-Type: application/json

{
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Respuesta:**
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### 3. Logout
```http
POST /logout
Content-Type: application/json

{
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Respuesta:**
```json
{
  "message": "Logged out successfully"
}
```

### 4. Validar Sesión (para Nginx auth_request)
```http
GET /auth
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Respuesta (200 OK):**
```json
{
  "valid": true,
  "userId": 1,
  "username": "admin"
}
```

**Respuesta (401 Unauthorized):**
```json
{
  "statusCode": 401,
  "message": "Unauthorized"
}
```

## 🔐 Seguridad

- Contraseñas hasheadas con bcrypt (salt rounds: 10)
- JWT con expiración corta (15 minutos)
- Refresh tokens con expiración larga (7 días)
- Refresh tokens hasheados en base de datos
- Cookies con flags de seguridad (httpOnly, secure, sameSite)
- Validación de DTOs con class-validator
- Sin exposición de información sensible en respuestas

## 🏗️ Arquitectura

```
src/
├── config/
│   └── database.config.ts
├── dto/
│   ├── login-request.dto.ts
│   ├── login-response.dto.ts
│   ├── refresh-token.dto.ts
│   ├── logout.dto.ts
│   └── user.dto.ts
├── entities/
│   └── user.entity.ts
├── mappers/
│   └── user.mapper.ts
├── modules/
│   ├── auth/
│   │   ├── guards/
│   │   │   └── jwt-auth.guard.ts
│   │   ├── strategies/
│   │   │   └── jwt.strategy.ts
│   │   ├── auth.controller.ts
│   │   ├── auth.module.ts
│   │   └── auth.service.ts
│   └── users/
│       ├── users.module.ts
│       └── users.service.ts
├── app.module.ts
└── main.ts
```

## 🔄 Integración con Nginx

Configuración de ejemplo para `auth_request`:

```nginx
location /protected {
    auth_request /auth;
    
    # Tu contenido protegido aquí
    proxy_pass http://backend:8080;
}

location = /auth {
    internal;
    proxy_pass http://auth-service:3000/auth;
    proxy_pass_request_body off;
    proxy_set_header Content-Length "";
    proxy_set_header X-Original-URI $request_uri;
}
```

## 🔧 Variables de Entorno

```env
JWT_SECRET=your-super-secret-jwt-key-change-in-production
JWT_EXPIRATION=15m
REFRESH_TOKEN_SECRET=your-super-secret-refresh-token-key-change-in-production
REFRESH_TOKEN_EXPIRATION=7d
PORT=3000
NODE_ENV=development
CORS_ORIGIN=http://localhost:3000
```

## 🧪 Migración a Redis (Producción)

Para producción, se recomienda migrar el almacenamiento de refresh tokens a Redis:

1. Instalar Redis: `npm install @nestjs/redis ioredis`
2. Crear `RedisModule` y `RedisService`
3. Modificar `AuthService` para usar Redis en lugar de la columna `refreshToken`
4. Implementar TTL automático para tokens

## 📝 Notas Técnicas

- **Base de datos:** SQLite en memoria (equivalente a H2 en Java)
- **ORM:** TypeORM con sincronización automática en desarrollo
- **Usuario inicial:** Se crea automáticamente al iniciar la aplicación
- **Tokens:** Almacenados hasheados en base de datos
- **Cookies:** Configuradas con flags de seguridad apropiados

## 🛡️ OWASP Compliance

- ✅ A01:2021 – Broken Access Control: JWT con validación estricta
- ✅ A02:2021 – Cryptographic Failures: bcrypt para passwords
- ✅ A03:2021 – Injection: TypeORM con prepared statements
- ✅ A04:2021 – Insecure Design: Arquitectura con separación de concerns
- ✅ A05:2021 – Security Misconfiguration: Configuración segura por defecto
- ✅ A07:2021 – Identification and Authentication Failures: JWT + refresh tokens

## 📄 Licencia

MIT
