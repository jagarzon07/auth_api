# Guía de Seguridad

## 🔐 Configuración de Secrets

Este proyecto utiliza un sistema de configuración centralizado que **requiere** variables de entorno para los secrets de seguridad.

### Variables Obligatorias

Las siguientes variables **DEBEN** configurarse antes de ejecutar la aplicación:

- `JWT_SECRET`: Secret para firmar tokens JWT de acceso
- `REFRESH_TOKEN_SECRET`: Secret para firmar refresh tokens

### ¿Por qué son obligatorias?

El código incluye validación en tiempo de inicio (`src/config/env.config.ts`) que verifica la presencia de estos secrets. Si faltan, la aplicación **no iniciará** y mostrará un error claro:

```
Missing required environment variables: JWT_SECRET, REFRESH_TOKEN_SECRET
```

## 🛡️ Mejores Prácticas

### 1. Generación de Secrets

**Nunca uses valores predecibles o de ejemplo en producción**. Genera secrets criptográficamente seguros:

```bash
# Generar un secret seguro (32 bytes en base64)
openssl rand -base64 32

# Generar múltiples secrets
openssl rand -base64 32 > jwt_secret.txt
openssl rand -base64 32 > refresh_token_secret.txt
```

### 2. Almacenamiento de Secrets

#### Desarrollo Local

```bash
# Usar archivo .env (ya está en .gitignore)
echo "JWT_SECRET=$(openssl rand -base64 32)" > .env
echo "REFRESH_TOKEN_SECRET=$(openssl rand -base64 32)" >> .env
```

#### Docker / Docker Compose

```bash
# Usar archivo .env.docker (ya está en .gitignore)
cp .env.docker.example .env.docker
# Editar y agregar tus secrets
nano .env.docker

# Ejecutar con el archivo de entorno
docker-compose --env-file .env.docker up -d
```

#### Producción

**Opción 1: Variables de Entorno del Sistema**
```bash
export JWT_SECRET="tu-secret-super-seguro"
export REFRESH_TOKEN_SECRET="tu-otro-secret-super-seguro"
```

**Opción 2: Docker Secrets (Docker Swarm)**
```bash
echo "secret-value" | docker secret create jwt_secret -
echo "secret-value" | docker secret create refresh_token_secret -
```

**Opción 3: Kubernetes Secrets**
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: auth-secrets
type: Opaque
data:
  jwt-secret: <base64-encoded-value>
  refresh-token-secret: <base64-encoded-value>
```

**Opción 4: Gestores de Secrets (Recomendado)**
- AWS Secrets Manager
- HashiCorp Vault
- Azure Key Vault
- Google Secret Manager

### 3. Rotación de Secrets

Los secrets deben rotarse periódicamente:

1. **Generar nuevos secrets**
2. **Actualizar la configuración** sin detener el servicio
3. **Invalidar tokens antiguos** (opcional, dependiendo de la estrategia)
4. **Monitorear** el cambio

### 4. Nunca Commitear Secrets

El proyecto incluye protecciones:

```gitignore
# .gitignore
.env
.env.local
.env.*.local
.env.docker
```

```dockerignore
# .dockerignore
.env
.env.docker
.env.docker.example
```

## 🚨 Qué NO Hacer

❌ **NO** usar valores de ejemplo en producción
❌ **NO** commitear archivos .env al repositorio
❌ **NO** compartir secrets por email/chat
❌ **NO** hardcodear secrets en el código
❌ **NO** usar el mismo secret para JWT y Refresh Token
❌ **NO** usar secrets cortos o predecibles

## ✅ Checklist de Seguridad

Antes de desplegar a producción:

- [ ] Secrets generados con `openssl rand -base64 32`
- [ ] Archivo `.env.docker` configurado y NO commiteado
- [ ] `JWT_SECRET` y `REFRESH_TOKEN_SECRET` son diferentes
- [ ] Secrets tienen al menos 32 caracteres
- [ ] CORS_ORIGIN configurado con el dominio correcto
- [ ] NODE_ENV=production
- [ ] HTTPS habilitado (reverse proxy)
- [ ] Rate limiting implementado
- [ ] Logs de seguridad configurados
- [ ] Backups automáticos de la BD
- [ ] Plan de rotación de secrets documentado

## 📋 Arquitectura de Seguridad

### Flujo de Configuración

```
1. Inicio de la aplicación
   ↓
2. Carga de variables de entorno (process.env)
   ↓
3. Validación en env.config.ts (validateEnvConfig)
   ↓
4. Si faltan secrets → Error y detención
   ↓
5. Si todo OK → Configuración centralizada en envConfig
   ↓
6. Módulos usan envConfig (no process.env directamente)
```

### Archivos Clave

- `src/config/env.config.ts`: Configuración centralizada y validación
- `src/main.ts`: Validación al inicio de la aplicación
- `src/modules/auth/*.ts`: Uso de secrets para JWT

## 🔍 Auditoría

Para verificar que no hay secrets hardcodeados:

```bash
# Buscar posibles secrets hardcodeados
grep -r "secret.*=.*['\"]" src/ --exclude-dir=node_modules

# Verificar que se usa envConfig
grep -r "process.env" src/ --exclude-dir=node_modules
```

## 📞 Reporte de Vulnerabilidades

Si encuentras una vulnerabilidad de seguridad, por favor **NO** abras un issue público. Contacta directamente al equipo de desarrollo.

## 📚 Referencias

- [OWASP JWT Security Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/JSON_Web_Token_for_Java_Cheat_Sheet.html)
- [NestJS Security Best Practices](https://docs.nestjs.com/security/authentication)
- [Docker Secrets](https://docs.docker.com/engine/swarm/secrets/)
