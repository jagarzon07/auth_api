# Arquitectura del Sistema

## 📐 Diagrama de Configuración

```
┌─────────────────────────────────────────────────────────────┐
│                     VARIABLES DE ENTORNO                     │
│  (.env para desarrollo / .env.docker para producción)       │
│                                                              │
│  JWT_SECRET=xxx                                             │
│  REFRESH_TOKEN_SECRET=xxx                                   │
│  PORT=3000                                                  │
│  NODE_ENV=production                                        │
│  CORS_ORIGIN=http://localhost:3000                         │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│              src/config/env.config.ts                        │
│                                                              │
│  1. Carga process.env                                       │
│  2. Valida variables requeridas                             │
│  3. Exporta envConfig centralizado                          │
│                                                              │
│  export const envConfig = {                                 │
│    jwt: { secret, expiresIn },                             │
│    refreshToken: { secret, expiresIn },                    │
│    cors: { origin },                                       │
│    ...                                                      │
│  }                                                          │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│                    src/main.ts                               │
│                                                              │
│  async function bootstrap() {                               │
│    validateEnvConfig(); // ← Valida al inicio              │
│    const app = await NestFactory.create(AppModule);        │
│    ...                                                      │
│  }                                                          │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│                  MÓDULOS DE LA APLICACIÓN                    │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  auth.module.ts                                      │  │
│  │  JwtModule.register({                                │  │
│  │    secret: envConfig.jwt.secret  ← Usa envConfig    │  │
│  │  })                                                  │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  auth.service.ts                                     │  │
│  │  this.jwtService.sign(payload, {                     │  │
│  │    secret: envConfig.refreshToken.secret             │  │
│  │  })                                                  │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  jwt.strategy.ts                                     │  │
│  │  super({                                             │  │
│  │    secretOrKey: envConfig.jwt.secret                 │  │
│  │  })                                                  │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## 🔐 Flujo de Seguridad

```
┌─────────────────────────────────────────────────────────────┐
│                    INICIO DE LA APLICACIÓN                   │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
              ┌────────────────┐
              │ validateEnvConfig() │
              └────────┬───────┘
                       │
         ┌─────────────┴─────────────┐
         │                           │
         ▼                           ▼
    ✅ Secrets OK              ❌ Secrets faltantes
         │                           │
         │                           ▼
         │                  ┌────────────────────┐
         │                  │ Throw Error:       │
         │                  │ "Missing required  │
         │                  │  env variables"    │
         │                  └────────────────────┘
         │                           │
         │                           ▼
         │                    APLICACIÓN NO INICIA
         │
         ▼
┌─────────────────────────────────────────────────────────────┐
│              APLICACIÓN INICIADA CORRECTAMENTE               │
│                                                              │
│  - Todos los secrets configurados                           │
│  - envConfig disponible en toda la app                      │
│  - No hay valores hardcodeados                              │
└─────────────────────────────────────────────────────────────┘
```

## 🐳 Arquitectura Docker

```
┌─────────────────────────────────────────────────────────────┐
│                      .env.docker                             │
│  (Variables de entorno externas, NO en la imagen)           │
│                                                              │
│  JWT_SECRET=xxx                                             │
│  REFRESH_TOKEN_SECRET=xxx                                   │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│              docker-compose.yml                              │
│                                                              │
│  environment:                                               │
│    - JWT_SECRET=${JWT_SECRET}                              │
│    - REFRESH_TOKEN_SECRET=${REFRESH_TOKEN_SECRET}          │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│                    CONTENEDOR DOCKER                         │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  Variables de entorno inyectadas en runtime          │  │
│  │  (NO hardcodeadas en la imagen)                      │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  Aplicación NestJS                                   │  │
│  │  - Lee process.env                                   │  │
│  │  - Valida con validateEnvConfig()                    │  │
│  │  - Usa envConfig                                     │  │
│  └──────────────────────────────────────────────────────┘  │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  Volumen persistente: h2-data                        │  │
│  │  /app/data/database ← Base de datos H2              │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## 📁 Estructura de Archivos

```
auth/
├── src/
│   ├── config/
│   │   ├── env.config.ts          ← ⭐ Configuración centralizada
│   │   └── database.config.ts     ← Usa envConfig
│   ├── modules/
│   │   └── auth/
│   │       ├── auth.module.ts     ← Usa envConfig
│   │       ├── auth.service.ts    ← Usa envConfig
│   │       ├── auth.controller.ts ← Usa envConfig
│   │       └── strategies/
│   │           └── jwt.strategy.ts ← Usa envConfig
│   └── main.ts                    ← Valida al inicio
│
├── .env                           ← Desarrollo (gitignored)
├── .env.example                   ← Template de ejemplo
├── .env.docker                    ← Docker/Producción (gitignored)
├── .env.docker.example            ← Template para Docker
│
├── Dockerfile                     ← Sin secrets hardcodeados
├── docker-compose.yml             ← Lee variables de .env.docker
├── .dockerignore                  ← Excluye archivos sensibles
│
├── setup-env.sh                   ← ⭐ Script de configuración
├── README.md                      ← Documentación principal
├── DOCKER_README.md               ← Guía de Docker
├── SECURITY.md                    ← ⭐ Guía de seguridad
├── ARCHITECTURE.md                ← Este archivo
└── CHANGELOG.md                   ← Historial de cambios
```

## 🔄 Flujo de Autenticación

```
┌─────────────┐
│   Cliente   │
└──────┬──────┘
       │
       │ POST /login
       │ { username, password }
       ▼
┌─────────────────────────────────────────────────────────────┐
│                    AuthController                            │
│  - Recibe credenciales                                      │
│  - Llama a AuthService.login()                              │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│                    AuthService                               │
│  1. Valida usuario/contraseña                               │
│  2. Genera JWT con envConfig.jwt.secret                     │
│  3. Genera Refresh Token con envConfig.refreshToken.secret  │
│  4. Guarda refresh token hasheado en BD                     │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│                    AuthController                            │
│  - Configura cookies (httpOnly, secure según envConfig)     │
│  - Retorna tokens al cliente                                │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────┐
│   Cliente   │
│  - accessToken (15min)                                      │
│  - refreshToken (7d)                                        │
└─────────────┘
```

## 🛡️ Capas de Seguridad

```
┌─────────────────────────────────────────────────────────────┐
│  CAPA 1: Validación al Inicio                               │
│  - validateEnvConfig() verifica secrets obligatorios        │
│  - Aplicación no inicia si faltan variables                 │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│  CAPA 2: Configuración Centralizada                         │
│  - envConfig como única fuente de verdad                    │
│  - No hay process.env disperso en el código                 │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│  CAPA 3: Secrets Externos                                   │
│  - Secrets en archivos .env (gitignored)                    │
│  - No hay valores hardcodeados en el código                 │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│  CAPA 4: Docker Isolation                                   │
│  - Variables inyectadas en runtime                          │
│  - Imagen no contiene secrets                               │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
┌─────────────────────────────────────────────────────────────┐
│  CAPA 5: Cookies Seguras                                    │
│  - httpOnly: true (no accesible desde JS)                   │
│  - secure: true en producción (solo HTTPS)                  │
│  - sameSite: strict (protección CSRF)                       │
└─────────────────────────────────────────────────────────────┘
```

## 🔧 Puntos de Configuración

### 1. Desarrollo Local
```bash
# Configurar
./setup-env.sh  # Opción 1

# Ejecutar
npm run start:dev
```

### 2. Docker Local
```bash
# Configurar
cp .env.docker.example .env.docker
# Editar .env.docker

# Ejecutar
docker-compose --env-file .env.docker up -d
```

### 3. Producción
```bash
# Opción A: Variables de entorno del sistema
export JWT_SECRET="..."
export REFRESH_TOKEN_SECRET="..."

# Opción B: Docker Secrets
echo "secret" | docker secret create jwt_secret -

# Opción C: Kubernetes Secrets
kubectl create secret generic auth-secrets \
  --from-literal=jwt-secret=xxx \
  --from-literal=refresh-token-secret=xxx

# Opción D: Gestores de Secrets
# AWS Secrets Manager, HashiCorp Vault, etc.
```

## 📊 Ventajas de esta Arquitectura

✅ **Seguridad por Defecto**
- No hay secrets en el código fuente
- Validación obligatoria al inicio
- Separación clara de configuración

✅ **Mantenibilidad**
- Configuración centralizada en un solo lugar
- Fácil de actualizar y testear
- Código más limpio y predecible

✅ **Escalabilidad**
- Compatible con Docker, Kubernetes
- Fácil integración con gestores de secrets
- Preparado para múltiples entornos

✅ **Developer Experience**
- Script de setup automático
- Documentación completa
- Mensajes de error claros

✅ **Compliance**
- Alineado con OWASP
- Cumple mejores prácticas de seguridad
- Auditable y trazable
