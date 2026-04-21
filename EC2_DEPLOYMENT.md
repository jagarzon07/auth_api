# Guía de Despliegue en EC2 (Sin Docker)

Esta guía te ayudará a desplegar la aplicación NestJS directamente en una instancia EC2 de AWS.

## 📋 Requisitos Previos en EC2

- Ubuntu 20.04 o superior (o Amazon Linux 2)
- Node.js 12.22.12 (compatible con versiones 12.x)
- npm 6.x o superior
- Git
- PM2 (para mantener la app corriendo)

## 🚀 Paso 1: Preparar la Instancia EC2

### Conectarse a EC2

```bash
ssh -i tu-llave.pem ubuntu@tu-ec2-ip
```

### Verificar Node.js (Ya instalado)

```bash
# Verificar versión de Node.js
node --version  # Debe mostrar v12.22.12
npm --version   # Debe mostrar 6.x o superior

# Si necesitas instalar Node.js 12.x (solo si no está instalado)
# curl -fsSL https://deb.nodesource.com/setup_12.x | sudo -E bash -
# sudo apt install -y nodejs
```

⚠️ **IMPORTANTE**: El proyecto está configurado para funcionar con Node.js 12.22.12. No actualices Node.js a una versión superior si el servidor tiene restricciones.

### Instalar PM2 (Process Manager)

```bash
sudo npm install -g pm2

# Configurar PM2 para iniciar al arrancar el sistema
pm2 startup
# Ejecuta el comando que PM2 te muestre
```

### Instalar Git (si no está instalado)

```bash
sudo apt install -y git
```

## 📦 Paso 2: Clonar y Configurar el Proyecto

### Clonar el repositorio

```bash
cd /home/ubuntu
git clone https://github.com/jagarzon07/auth_api.git
cd auth_api
```

### Configurar variables de entorno

**Opción A: Crear .env manualmente**

```bash
cat > .env << 'EOF'
# Environment Variables - EC2 Production

NODE_ENV=production
PORT=3000

# SECRETS - IMPORTANTE: Usa tus propios valores seguros
JWT_SECRET=BJhP9AvSjvBBt3HzB3Yy36+ou8BRB5Sv63Ikz4MFYb4=
REFRESH_TOKEN_SECRET=7h4Me1VixoPUC5eRUac1BKN6GpuyI+Pbs7KlWujyT6g=

# Token Configuration
JWT_EXPIRATION=30m
REFRESH_TOKEN_EXPIRATION=1d

# CORS - IMPORTANTE: Cambia a tu dominio
CORS_ORIGIN=http://tu-dominio.com

# Database
DB_PATH=/home/ubuntu/auth_api/database
EOF
```

**Opción B: Usar el script de configuración**

```bash
./setup-env.sh
# Selecciona opción 1 (.env para desarrollo local)
```

**Opción C: Subir .env desde tu máquina local**

```bash
# En tu máquina local
scp -i tu-llave.pem .env ubuntu@tu-ec2-ip:/home/ubuntu/auth_api/
```

### Ajustar variables para producción

Edita el archivo `.env` y cambia:

```bash
nano .env
```

**Cambios importantes:**
- `CORS_ORIGIN`: Cambia a tu dominio real (ej: `https://api.tudominio.com`)
- `DB_PATH`: Usa ruta absoluta (ej: `/home/ubuntu/auth_api/database`)
- Verifica que `NODE_ENV=production`

## 🔨 Paso 3: Instalar Dependencias y Compilar

```bash
# Instalar dependencias
npm install

# Compilar el proyecto TypeScript
npm run build

# Verificar que se creó la carpeta dist/
ls -la dist/
```

## ▶️ Paso 4: Ejecutar la Aplicación

### Opción A: Con PM2 (Recomendado para producción)

```bash
# Iniciar con PM2
pm2 start dist/main.js --name auth-api

# Ver logs
pm2 logs auth-api

# Ver estado
pm2 status

# Guardar configuración para que se inicie al reiniciar
pm2 save

# Comandos útiles
pm2 restart auth-api    # Reiniciar
pm2 stop auth-api       # Detener
pm2 delete auth-api     # Eliminar
```

### Opción B: Directamente con Node (solo para pruebas)

```bash
# Ejecutar
npm run start:prod

# O directamente
node dist/main.js
```

## 🔧 Paso 5: Configurar Security Groups en AWS

En la consola de AWS, configura el Security Group de tu EC2:

**Reglas de entrada (Inbound Rules):**

| Tipo | Protocolo | Puerto | Origen | Descripción |
|------|-----------|--------|--------|-------------|
| SSH | TCP | 22 | Tu IP | Acceso SSH |
| Custom TCP | TCP | 3000 | 0.0.0.0/0 | API NestJS |
| HTTP | TCP | 80 | 0.0.0.0/0 | Nginx (opcional) |
| HTTPS | TCP | 443 | 0.0.0.0/0 | Nginx SSL (opcional) |

## 🧪 Paso 6: Verificar que Funciona

```bash
# Desde la EC2
curl http://localhost:3000

# Desde tu máquina local
curl http://tu-ec2-ip:3000

# Probar login
curl -X POST http://tu-ec2-ip:3000/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"123456"}'
```

## 🔒 Paso 7: Configurar Nginx como Reverse Proxy (Opcional pero Recomendado)

### Instalar Nginx

```bash
sudo apt install -y nginx
```

### Configurar Nginx

```bash
sudo nano /etc/nginx/sites-available/auth-api
```

Agregar:

```nginx
server {
    listen 80;
    server_name tu-dominio.com;  # O tu-ec2-ip

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }
}
```

### Activar configuración

```bash
# Crear enlace simbólico
sudo ln -s /etc/nginx/sites-available/auth-api /etc/nginx/sites-enabled/

# Verificar configuración
sudo nginx -t

# Reiniciar Nginx
sudo systemctl restart nginx

# Habilitar al inicio
sudo systemctl enable nginx
```

Ahora puedes acceder en: `http://tu-dominio.com` (puerto 80)

### Configurar SSL con Let's Encrypt (Recomendado)

```bash
# Instalar Certbot
sudo apt install -y certbot python3-certbot-nginx

# Obtener certificado SSL
sudo certbot --nginx -d tu-dominio.com

# Renovación automática (ya configurada)
sudo certbot renew --dry-run
```

## 📊 Paso 8: Monitoreo y Logs

### Ver logs de PM2

```bash
# Logs en tiempo real
pm2 logs auth-api

# Logs de errores
pm2 logs auth-api --err

# Limpiar logs
pm2 flush
```

### Monitoreo con PM2

```bash
# Dashboard interactivo
pm2 monit

# Información detallada
pm2 info auth-api

# Uso de recursos
pm2 list
```

## 🔄 Paso 9: Actualizar la Aplicación

```bash
# Ir al directorio del proyecto
cd /home/ubuntu/auth_api

# Detener la aplicación
pm2 stop auth-api

# Actualizar código
git pull origin master

# Reinstalar dependencias (si hay cambios)
npm install

# Recompilar
npm run build

# Reiniciar
pm2 restart auth-api

# Ver logs
pm2 logs auth-api
```

## 🛡️ Paso 10: Seguridad Adicional

### Configurar Firewall UFW

```bash
# Habilitar UFW
sudo ufw enable

# Permitir SSH
sudo ufw allow 22

# Permitir HTTP/HTTPS (si usas Nginx)
sudo ufw allow 80
sudo ufw allow 443

# O permitir puerto 3000 directamente
sudo ufw allow 3000

# Ver estado
sudo ufw status
```

### Proteger .env

```bash
# Asegurar permisos del archivo .env
chmod 600 .env

# Verificar que .env no esté en Git
cat .gitignore | grep .env
```

## 📝 Comandos Útiles

```bash
# Ver procesos de Node
ps aux | grep node

# Ver puerto 3000
sudo lsof -i :3000

# Reiniciar EC2
sudo reboot

# Ver uso de disco
df -h

# Ver uso de memoria
free -h

# Ver logs del sistema
sudo journalctl -u nginx -f
```

## 🐛 Troubleshooting

### La aplicación no inicia

```bash
# Verificar logs
pm2 logs auth-api --lines 100

# Verificar variables de entorno
cat .env

# Verificar que Node.js funciona
node --version

# Verificar compilación
ls -la dist/
```

### Error de permisos en database

```bash
# Dar permisos al directorio
chmod 755 /home/ubuntu/auth_api
chmod 644 /home/ubuntu/auth_api/database
```

### Puerto 3000 ya en uso

```bash
# Ver qué proceso usa el puerto
sudo lsof -i :3000

# Matar el proceso
sudo kill -9 PID
```

### No se puede conectar desde fuera

1. Verifica Security Groups en AWS
2. Verifica que la app escucha en 0.0.0.0 (no solo localhost)
3. Verifica firewall UFW

## 📚 Recursos Adicionales

- [PM2 Documentation](https://pm2.keymetrics.io/)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [Let's Encrypt](https://letsencrypt.org/)
- [AWS EC2 User Guide](https://docs.aws.amazon.com/ec2/)

## ✅ Checklist de Despliegue

- [ ] EC2 instancia creada y accesible
- [ ] Node.js 20.x instalado
- [ ] PM2 instalado globalmente
- [ ] Repositorio clonado
- [ ] Archivo .env configurado con secrets seguros
- [ ] CORS_ORIGIN actualizado a tu dominio
- [ ] Dependencias instaladas (`npm install`)
- [ ] Proyecto compilado (`npm run build`)
- [ ] Aplicación corriendo con PM2
- [ ] Security Groups configurados
- [ ] Nginx configurado (opcional)
- [ ] SSL configurado (opcional)
- [ ] PM2 configurado para auto-inicio
- [ ] Logs funcionando correctamente
- [ ] Endpoints probados y funcionando
