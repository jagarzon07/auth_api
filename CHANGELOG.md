# Changelog

## [2.1.0] - 2026-04-20

### 🔄 Compatibilidad con Node.js 12.22.12

#### Cambios Principales
- ⬇️ **BREAKING**: Downgrade de dependencias para compatibilidad con Node.js 12.22.12
- ✅ NestJS: v10.x → **v8.4.7**
- ✅ TypeScript: v5.3.x → **v4.7.4**
- ✅ TypeScript target: ES2021 → **ES2019**
- ✅ Dockerfile actualizado a `node:12-alpine`

#### Archivos Modificados
- `package.json` - Todas las dependencias ajustadas + engines field
- `tsconfig.json` - Target actualizado a ES2019
- `Dockerfile` - Base image cambiada a node:12-alpine
- `EC2_DEPLOYMENT.md` - Instrucciones para Node.js 12
- `README.md` - Requisitos actualizados

#### Nuevos Archivos
- `NODE12_COMPATIBILITY.md` - Documentación completa de compatibilidad
- `MIGRATION_TO_NODE12.md` - Guía de migración y resumen

#### Funcionalidades
- ✅ Todas las funcionalidades siguen operativas
- ✅ Autenticación JWT funcionando
- ✅ Base de datos H2 compatible
- ✅ Sin cambios en la API

---

## [2.0.0] - 2026-04-20

### 🔒 Seguridad - BREAKING CHANGES

#### Eliminación de Valores Hardcodeados
- **BREAKING**: Removidos todos los valores por defecto de `JWT_SECRET` y `REFRESH_TOKEN_SECRET`
- Las variables `JWT_SECRET` y `REFRESH_TOKEN_SECRET` ahora son **obligatorias**
- La aplicación validará la presencia de estos secrets al inicio y fallará si no están configurados

#### Nueva Arquitectura de Configuración
- ✅ Creado módulo centralizado de configuración (`src/config/env.config.ts`)
- ✅ Validación automática de variables de entorno requeridas
- ✅ Todos los módulos ahora usan `envConfig` en lugar de `process.env` directamente
- ✅ Mejor tipado y mantenibilidad del código

### 🐳 Docker

#### Configuración Mejorada
- ✅ Dockerfile actualizado sin secrets hardcodeados
- ✅ Docker Compose configurado para usar variables de entorno externas
- ✅ Soporte para archivo `.env.docker` separado de desarrollo
- ✅ Volumen persistente para base de datos H2

#### Nuevos Archivos
- `Dockerfile` - Build multi-stage optimizado
- `docker-compose.yml` - Orquestación completa
- `.dockerignore` - Optimización de build
- `.env.docker.example` - Template para producción
- `DOCKER_README.md` - Documentación completa de Docker

### 📚 Documentación

#### Nuevos Recursos
- `SECURITY.md` - Guía completa de seguridad y mejores prácticas
- `DOCKER_README.md` - Instrucciones detalladas de Docker
- `setup-env.sh` - Script interactivo para configurar variables de entorno
- `CHANGELOG.md` - Este archivo

#### Actualizaciones
- `README.md` - Actualizado con instrucciones de configuración obligatoria
- `.env.example` - Agregada variable `DB_PATH`

### 🔧 Archivos Modificados

#### Código Fuente
- `src/config/env.config.ts` - **NUEVO**: Configuración centralizada y validación
- `src/config/database.config.ts` - Usa `envConfig` en lugar de `process.env`
- `src/main.ts` - Validación de variables al inicio
- `src/modules/auth/auth.module.ts` - Usa `envConfig`
- `src/modules/auth/auth.service.ts` - Usa `envConfig` para refresh tokens
- `src/modules/auth/auth.controller.ts` - Usa `envConfig` para cookies
- `src/modules/auth/strategies/jwt.strategy.ts` - Usa `envConfig`

#### Configuración
- `.gitignore` - Agregados `.env.docker` y archivos de base de datos
- `.env.example` - Agregada variable `DB_PATH`

### ⚠️ Migración desde v1.x

Si estás actualizando desde una versión anterior:

1. **Configurar secrets obligatorios:**
   ```bash
   ./setup-env.sh
   ```

2. **O manualmente:**
   ```bash
   # Generar secrets
   openssl rand -base64 32  # Para JWT_SECRET
   openssl rand -base64 32  # Para REFRESH_TOKEN_SECRET
   
   # Agregar a .env
   echo "JWT_SECRET=tu-secret-generado" >> .env
   echo "REFRESH_TOKEN_SECRET=tu-otro-secret-generado" >> .env
   ```

3. **Para Docker:**
   ```bash
   cp .env.docker.example .env.docker
   # Editar .env.docker con tus secrets
   docker-compose --env-file .env.docker up -d
   ```

### 🎯 Beneficios

- ✅ **Mayor Seguridad**: No hay secrets hardcodeados en el código
- ✅ **Mejor Práctica**: Separación de configuración y código
- ✅ **Validación Temprana**: Errores claros si faltan variables requeridas
- ✅ **Docker Ready**: Configuración completa para contenedores
- ✅ **Producción Ready**: Arquitectura preparada para despliegue real
- ✅ **Documentación**: Guías completas de seguridad y Docker

### 📝 Notas Técnicas

- La validación de variables se ejecuta en `bootstrap()` antes de crear la aplicación
- Los secrets deben tener al menos 32 caracteres para seguridad óptima
- El archivo `.env.docker` está en `.gitignore` para prevenir commits accidentales
- La base de datos H2 persiste en volumen Docker `h2-data`

---

## [1.0.0] - Versión Inicial

- Sistema de autenticación JWT
- Refresh tokens
- Base de datos H2 (sql.js)
- Usuario por defecto
- Endpoints de login, refresh, logout
- Integración con Nginx auth_request
