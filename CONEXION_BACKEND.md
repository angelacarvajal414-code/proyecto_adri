# Conexión Flutter ↔ Backend (proyecto_adri)

## 1. Levantar el backend

```bash
cd backend
npm install
npm run dev
```

Debe quedar en: `http://localhost:3000`

## 2. URL del API en Flutter

Archivo: `lib/services/api_service.dart`

| Plataforma | URL automática |
|------------|----------------|
| Android emulador | `http://10.0.2.2:3000` |
| iOS / Desktop / Web | `http://localhost:3000` |
| Dispositivo físico | Cambia `ApiService.overrideBaseUrl` |

Ejemplo dispositivo físico (misma WiFi):

```dart
// En main.dart, antes de runApp:
ApiService.overrideBaseUrl = 'http://192.168.1.10:3000';
```

## 3. Autenticación

Tras login exitoso se guarda en `SessionService`:

- `token` → header `Authorization: Bearer <token>`
- `usuario` → incluye `rol` (`cliente`, `admin`, `cocina`, `mesero`)

La navegación post-login usa `irHomePorRol()`:

- **cliente** → Menú
- **admin** → Panel administrador
- **cocina** → Cocina pedidos
- **mesero** → Mesas

## 4. Endpoints usados

Las pantallas de autenticación usan las siguientes rutas:

| Flujo | Método y ruta |
|-------|---------------|
| Registro | `POST /api/auth/register` (`nombre`, `correo`, `telefono`, `password`) |
| Login | `POST /api/auth/login` (`correo`, `password`) |
| Verificar cuenta | `POST /api/auth/verificar-cuenta` (`correo`, `codigo`) |
| Reenviar verificación | `POST /api/auth/reenviar-codigo` (`correo`) |
| Solicitar recuperación | `POST /api/recuperar/forgot-password` (`correo`) |
| Cambiar contraseña | `POST /api/recuperar/verify-code` (`correo`, `codigo`, `nuevaContrasena`) |

Las rutas también están declaradas en `ApiRoutes` dentro de
`frontend/lib/services/api_service.dart`.

## 5. Registros pendientes de verificación

Antes de desplegar el backend con este flujo, ejecuta
`backend/migrations/20261028_registros_pendientes.sql` desde el SQL Editor de
Supabase. El script crea el almacenamiento temporal y la función que registra
la cuenta en `usuarios` únicamente cuando el código es válido y no ha expirado.
La variable `SUPABASE_KEY` del backend debe usar una clave secreta de servidor
(`service_role` o `secret`), nunca una clave pública (`anon` o `publishable`),
para que el servidor pueda acceder al almacenamiento temporal y ejecutar la función.

## 6. pubspec.yaml

Asegúrate de tener:

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.0

flutter:
  assets:
    - assets/imagenes/
```

## 7. Copiar al frontend del repo

Copia el contenido de este `lib/` y `assets/` dentro de `proyecto_adri/frontend/`.
