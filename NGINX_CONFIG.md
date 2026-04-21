# Configuración de Nginx con auth_request

## 🔧 Configuración Básica

```nginx
# /etc/nginx/nginx.conf o /etc/nginx/sites-available/default

upstream auth_backend {
    server localhost:3000;
}

upstream app_backend {
    server localhost:8080;
}

server {
    listen 80;
    server_name example.com;

    # Endpoint de autenticación (interno)
    location = /auth {
        internal;
        proxy_pass http://auth_backend/auth;
        proxy_pass_request_body off;
        proxy_set_header Content-Length "";
        proxy_set_header X-Original-URI $request_uri;
        proxy_set_header X-Original-Method $request_method;
    }

    # Rutas públicas (sin autenticación)
    location /login {
        proxy_pass http://auth_backend/login;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    location /refresh {
        proxy_pass http://auth_backend/refresh;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location /logout {
        proxy_pass http://auth_backend/logout;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    # Rutas protegidas
    location /api {
        auth_request /auth;
        
        # Pasar información del usuario a la aplicación
        auth_request_set $user_id $upstream_http_x_user_id;
        auth_request_set $username $upstream_http_x_username;
        
        proxy_pass http://app_backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-User-ID $user_id;
        proxy_set_header X-Username $username;
    }

    # Página de error para no autenticados
    error_page 401 = @error401;
    
    location @error401 {
        return 401 '{"statusCode": 401, "message": "Unauthorized"}';
        add_header Content-Type application/json;
    }
}
```

---

## 🔐 Configuración con HTTPS

```nginx
server {
    listen 443 ssl http2;
    server_name example.com;

    ssl_certificate /etc/ssl/certs/example.com.crt;
    ssl_certificate_key /etc/ssl/private/example.com.key;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;

    upstream auth_backend {
        server localhost:3000;
    }

    upstream app_backend {
        server localhost:8080;
    }

    # Configuración de auth_request
    location = /auth {
        internal;
        proxy_pass http://auth_backend/auth;
        proxy_pass_request_body off;
        proxy_set_header Content-Length "";
        proxy_set_header X-Original-URI $request_uri;
        proxy_set_header Authorization $http_authorization;
    }

    # Login endpoint
    location /login {
        proxy_pass http://auth_backend/login;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-Proto https;
    }

    # Protected routes
    location /api {
        auth_request /auth;
        
        auth_request_set $user_id $upstream_http_x_user_id;
        auth_request_set $username $upstream_http_x_username;
        
        proxy_pass http://app_backend;
        proxy_set_header X-User-ID $user_id;
        proxy_set_header X-Username $username;
    }
}
```

---

## 🍪 Configuración con Cookies

```nginx
server {
    listen 80;
    server_name example.com;

    # Auth request que extrae token de cookies
    location = /auth {
        internal;
        proxy_pass http://localhost:3000/auth;
        proxy_pass_request_body off;
        proxy_set_header Content-Length "";
        
        # Extraer token de cookie y pasarlo como header
        set $token "";
        if ($http_cookie ~* "accessToken=([^;]+)(?:;|$)") {
            set $token $1;
        }
        proxy_set_header Authorization "Bearer $token";
    }

    # Rutas protegidas
    location /dashboard {
        auth_request /auth;
        
        # Tu aplicación
        root /var/www/html;
        try_files $uri $uri/ /index.html;
    }
}
```

---

## 🔄 Configuración con Refresh Automático

```nginx
# Configuración avanzada con manejo de tokens expirados

map $upstream_http_x_token_expired $token_expired {
    default 0;
    "true" 1;
}

server {
    listen 80;
    server_name example.com;

    location = /auth {
        internal;
        proxy_pass http://localhost:3000/auth;
        proxy_pass_request_body off;
        proxy_set_header Content-Length "";
        proxy_set_header Authorization $http_authorization;
    }

    location /api {
        auth_request /auth;
        
        # Si el token expiró, redirigir a refresh
        if ($token_expired = 1) {
            return 307 /refresh-and-retry;
        }
        
        proxy_pass http://localhost:8080;
    }
}
```

---

## 📊 Logging y Monitoreo

```nginx
# Configuración con logs detallados

log_format auth_log '$remote_addr - $remote_user [$time_local] '
                    '"$request" $status $body_bytes_sent '
                    '"$http_referer" "$http_user_agent" '
                    'auth_status=$upstream_status';

server {
    listen 80;
    server_name example.com;

    access_log /var/log/nginx/auth_access.log auth_log;
    error_log /var/log/nginx/auth_error.log warn;

    location = /auth {
        internal;
        proxy_pass http://localhost:3000/auth;
        proxy_pass_request_body off;
        proxy_set_header Content-Length "";
        
        # Timeout para auth request
        proxy_connect_timeout 5s;
        proxy_read_timeout 5s;
    }

    location /api {
        auth_request /auth;
        
        # Log cuando falla la autenticación
        error_page 401 = @auth_failed;
        
        proxy_pass http://localhost:8080;
    }

    location @auth_failed {
        access_log /var/log/nginx/auth_failures.log;
        return 401 '{"error": "Authentication required"}';
        add_header Content-Type application/json;
    }
}
```

---

## 🧪 Testing de Configuración

```bash
# Verificar sintaxis de Nginx
sudo nginx -t

# Recargar configuración
sudo nginx -s reload

# Test de endpoint protegido sin token
curl -i http://localhost/api/protected
# Debe retornar 401

# Test con token válido
TOKEN="eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
curl -i http://localhost/api/protected \
  -H "Authorization: Bearer $TOKEN"
# Debe retornar 200
```

---

## 🐳 Docker Compose con Nginx

```yaml
version: '3.8'

services:
  auth:
    build: ./auth
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=production
      - JWT_SECRET=${JWT_SECRET}
    networks:
      - app-network

  app:
    build: ./app
    ports:
      - "8080:8080"
    networks:
      - app-network

  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf:ro
      - ./ssl:/etc/ssl:ro
    depends_on:
      - auth
      - app
    networks:
      - app-network

networks:
  app-network:
    driver: bridge
```

---

## 🔍 Troubleshooting

### Error: auth_request directive is not allowed
**Solución:** Verificar que el módulo `ngx_http_auth_request_module` esté compilado:
```bash
nginx -V 2>&1 | grep -o with-http_auth_request_module
```

### Error: upstream timed out
**Solución:** Aumentar timeouts:
```nginx
location = /auth {
    proxy_connect_timeout 10s;
    proxy_read_timeout 10s;
}
```

### Headers no se pasan correctamente
**Solución:** Verificar configuración de `proxy_set_header`:
```nginx
proxy_set_header Authorization $http_authorization;
proxy_set_header Cookie $http_cookie;
```
