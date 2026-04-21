# Ejemplos de API

## 📬 Postman Collection

### 1. Login

**Request:**
```http
POST http://localhost:3000/login
Content-Type: application/json

{
  "username": "admin",
  "password": "123456"
}
```

**cURL:**
```bash
curl -X POST http://localhost:3000/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "123456"
  }'
```

**Response:**
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOjEsInVzZXJuYW1lIjoiYWRtaW4iLCJpYXQiOjE3MTMyMjQwMDAsImV4cCI6MTcxMzIyNDkwMH0.signature",
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOjEsInVzZXJuYW1lIjoiYWRtaW4iLCJpYXQiOjE3MTMyMjQwMDAsImV4cCI6MTcxMzgyODgwMH0.signature",
  "user": {
    "id": 1,
    "name": "Administrator",
    "username": "admin",
    "createdAt": "2026-04-15T21:00:00.000Z",
    "updatedAt": "2026-04-15T21:00:00.000Z"
  }
}
```

---

### 2. Refresh Token

**Request:**
```http
POST http://localhost:3000/refresh
Content-Type: application/json

{
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**cURL:**
```bash
curl -X POST http://localhost:3000/refresh \
  -H "Content-Type: application/json" \
  -d '{
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }'
```

**Response:**
```json
{
  "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.newtoken.signature"
}
```

---

### 3. Validate Auth (para Nginx)

**Request:**
```http
GET http://localhost:3000/auth
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**cURL:**
```bash
curl -X GET http://localhost:3000/auth \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
```

**Response (Success - 200):**
```json
{
  "valid": true,
  "userId": 1,
  "username": "admin"
}
```

**Response (Unauthorized - 401):**
```json
{
  "statusCode": 401,
  "message": "Unauthorized"
}
```

---

### 4. Logout

**Request:**
```http
POST http://localhost:3000/logout
Content-Type: application/json

{
  "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**cURL:**
```bash
curl -X POST http://localhost:3000/logout \
  -H "Content-Type: application/json" \
  -d '{
    "refreshToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }'
```

**Response:**
```json
{
  "message": "Logged out successfully"
}
```

---

## 🔄 Flujo Completo de Autenticación

### Paso 1: Login
```bash
# Login y guardar tokens
RESPONSE=$(curl -s -X POST http://localhost:3000/login \
  -H "Content-Type: application/json" \
  -d '{"username": "admin", "password": "123456"}')

ACCESS_TOKEN=$(echo $RESPONSE | jq -r '.accessToken')
REFRESH_TOKEN=$(echo $RESPONSE | jq -r '.refreshToken')

echo "Access Token: $ACCESS_TOKEN"
echo "Refresh Token: $REFRESH_TOKEN"
```

### Paso 2: Usar Access Token
```bash
# Validar sesión
curl -X GET http://localhost:3000/auth \
  -H "Authorization: Bearer $ACCESS_TOKEN"
```

### Paso 3: Renovar Access Token
```bash
# Cuando el access token expire (15 min)
NEW_ACCESS=$(curl -s -X POST http://localhost:3000/refresh \
  -H "Content-Type: application/json" \
  -d "{\"refreshToken\": \"$REFRESH_TOKEN\"}" | jq -r '.accessToken')

echo "New Access Token: $NEW_ACCESS"
```

### Paso 4: Logout
```bash
# Cerrar sesión
curl -X POST http://localhost:3000/logout \
  -H "Content-Type: application/json" \
  -d "{\"refreshToken\": \"$REFRESH_TOKEN\"}"
```

---

## 🍪 Usando Cookies

Las cookies se configuran automáticamente en las respuestas. Para usarlas:

### Login con cookies
```bash
curl -X POST http://localhost:3000/login \
  -H "Content-Type: application/json" \
  -d '{"username": "admin", "password": "123456"}' \
  -c cookies.txt
```

### Usar cookies en requests subsecuentes
```bash
curl -X GET http://localhost:3000/auth \
  -b cookies.txt
```

---

## 🧪 Testing con JavaScript/Fetch

```javascript
// Login
const login = async () => {
  const response = await fetch('http://localhost:3000/login', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    credentials: 'include', // Para cookies
    body: JSON.stringify({
      username: 'admin',
      password: '123456'
    })
  });
  
  const data = await response.json();
  localStorage.setItem('accessToken', data.accessToken);
  localStorage.setItem('refreshToken', data.refreshToken);
  return data;
};

// Validate Auth
const validateAuth = async () => {
  const token = localStorage.getItem('accessToken');
  const response = await fetch('http://localhost:3000/auth', {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  });
  
  return response.json();
};

// Refresh Token
const refreshToken = async () => {
  const refreshToken = localStorage.getItem('refreshToken');
  const response = await fetch('http://localhost:3000/refresh', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ refreshToken })
  });
  
  const data = await response.json();
  localStorage.setItem('accessToken', data.accessToken);
  return data;
};

// Logout
const logout = async () => {
  const refreshToken = localStorage.getItem('refreshToken');
  await fetch('http://localhost:3000/logout', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ refreshToken })
  });
  
  localStorage.removeItem('accessToken');
  localStorage.removeItem('refreshToken');
};
```

---

## 🔍 Errores Comunes

### Error 401: Invalid credentials
```json
{
  "statusCode": 401,
  "message": "Invalid credentials"
}
```
**Solución:** Verificar username y password

### Error 401: Invalid refresh token
```json
{
  "statusCode": 401,
  "message": "Invalid refresh token"
}
```
**Solución:** El refresh token expiró o fue invalidado. Hacer login nuevamente.

### Error 400: Validation failed
```json
{
  "statusCode": 400,
  "message": ["username should not be empty"],
  "error": "Bad Request"
}
```
**Solución:** Verificar que todos los campos requeridos estén presentes
