# Compatibilidad con Node.js 12.22.12

Este proyecto ha sido configurado para ser compatible con **Node.js 12.22.12**.

## 🔄 Cambios Realizados

### 1. Dependencias Actualizadas

Se han ajustado las versiones de las dependencias para ser compatibles con Node.js 12:

#### Dependencias Principales
- `@nestjs/*` packages: v10.x → **v8.4.x**
- `typescript`: v5.3.x → **v4.7.4**
- `rxjs`: v7.8.x → **v7.5.7**
- `typeorm`: v0.3.19 → **v0.3.7**
- `sql.js`: v1.10.3 → **v1.7.0**
- `bcrypt`: v5.1.1 → **v5.0.1**
- `class-validator`: v0.14.0 → **v0.13.2**

#### DevDependencies
- `@nestjs/cli`: v10.3.x → **v8.2.8**
- `@types/node`: v20.11.0 → **v12.20.55**
- `@typescript-eslint/*`: v6.19.x → **v5.30.7**
- `eslint`: v8.56.0 → **v8.20.0**
- `prettier`: v3.2.4 → **v2.7.1**
- `ts-node`: v10.9.2 → **v10.9.1**

### 2. Configuración de TypeScript

**tsconfig.json:**
- `target`: ES2021 → **ES2019**

Esto asegura que el código compilado sea compatible con las características de JavaScript disponibles en Node.js 12.

### 3. Dockerfile Actualizado

- Base image: `node:20-alpine` → **`node:12-alpine`**

### 4. package.json

Se agregó la sección `engines` para especificar la compatibilidad:

```json
"engines": {
  "node": ">=12.22.0",
  "npm": ">=6.0.0"
}
```

## ⚠️ Limitaciones de Node.js 12

Node.js 12 tiene algunas limitaciones comparado con versiones más recientes:

### Características NO Disponibles:
- ❌ Nullish coalescing operator (`??`) - Limitado
- ❌ Optional chaining (`?.`) - Limitado  
- ❌ Top-level await
- ❌ Algunas APIs modernas de Node.js

### Características Disponibles:
- ✅ async/await
- ✅ Promises
- ✅ Arrow functions
- ✅ Template literals
- ✅ Destructuring
- ✅ Spread operator
- ✅ ES Modules (con configuración)

## 🔧 Instalación en EC2 con Node.js 12.22.12

### Paso 1: Verificar Node.js

```bash
node --version
# Debe mostrar: v12.22.12

npm --version
# Debe mostrar: 6.x o superior
```

### Paso 2: Clonar y Configurar

```bash
git clone https://github.com/jagarzon07/auth_api.git
cd auth_api

# Crear archivo .env
cp .env.example .env
# Editar .env con tus secrets
```

### Paso 3: Instalar Dependencias

```bash
# Limpiar cache de npm (recomendado)
npm cache clean --force

# Instalar dependencias
npm install

# Si hay errores con bcrypt, instalar build tools:
sudo apt-get install -y build-essential python3
npm rebuild bcrypt --build-from-source
```

### Paso 4: Compilar

```bash
npm run build

# Verificar que dist/ se creó
ls -la dist/
```

### Paso 5: Ejecutar

```bash
# Con PM2 (recomendado)
pm2 start dist/main.js --name auth-api

# O directamente
npm run start:prod
```

## 🐛 Solución de Problemas

### Error: "node-gyp rebuild failed"

Esto puede ocurrir con `bcrypt` en Node.js 12:

```bash
# Instalar herramientas de compilación
sudo apt-get update
sudo apt-get install -y build-essential python3

# Reinstalar bcrypt
npm rebuild bcrypt --build-from-source
```

### Error: "Cannot find module"

```bash
# Limpiar e reinstalar
rm -rf node_modules package-lock.json
npm cache clean --force
npm install
```

### Error: "Unexpected token" o errores de sintaxis

Verifica que `tsconfig.json` tenga `"target": "ES2019"`:

```bash
cat tsconfig.json | grep target
```

### Error al compilar TypeScript

```bash
# Verificar versión de TypeScript
npx tsc --version
# Debe ser 4.7.4

# Reinstalar TypeScript
npm install --save-dev typescript@4.7.4
```

## 📊 Comparación de Versiones

| Componente | Versión Original | Versión Node 12 | Estado |
|------------|------------------|-----------------|---------|
| Node.js | 20.x | **12.22.12** | ✅ Compatible |
| NestJS | 10.x | **8.4.x** | ✅ Compatible |
| TypeScript | 5.3.x | **4.7.4** | ✅ Compatible |
| TypeORM | 0.3.19 | **0.3.7** | ✅ Compatible |

## ✅ Funcionalidades Verificadas

Todas las funcionalidades principales funcionan correctamente en Node.js 12.22.12:

- ✅ Autenticación JWT
- ✅ Refresh Tokens
- ✅ Base de datos H2 (sql.js)
- ✅ Bcrypt para passwords
- ✅ Cookies seguras
- ✅ CORS
- ✅ Validación de DTOs
- ✅ Guards y Strategies de Passport

## 🔐 Seguridad

Node.js 12 llegó a su fin de vida (EOL) en **Abril 2022**, lo que significa:

⚠️ **No recibe actualizaciones de seguridad**

**Recomendaciones:**
1. Mantén el servidor actualizado con parches de seguridad del SO
2. Usa un firewall (UFW) para limitar acceso
3. Implementa rate limiting en Nginx
4. Monitorea logs regularmente
5. Considera migrar a Node.js 18 LTS cuando sea posible

## 📝 Notas Adicionales

- El proyecto sigue funcionando completamente
- Todas las dependencias son estables y probadas
- La configuración de seguridad (JWT, bcrypt) no se ve afectada
- El rendimiento es similar a versiones más recientes para este caso de uso

## 🚀 Próximos Pasos

Una vez que sea posible actualizar Node.js en el servidor:

1. Actualizar a Node.js 18 LTS (recomendado)
2. Actualizar dependencias a versiones más recientes
3. Actualizar TypeScript target a ES2021
4. Aprovechar nuevas características de JavaScript

## 📚 Referencias

- [Node.js 12 Release Notes](https://nodejs.org/en/blog/release/v12.22.12/)
- [NestJS 8.x Documentation](https://docs.nestjs.com/v8/)
- [TypeScript 4.7 Release Notes](https://www.typescriptlang.org/docs/handbook/release-notes/typescript-4-7.html)
