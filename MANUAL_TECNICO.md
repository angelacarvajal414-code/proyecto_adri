# Manual técnico — Rincón de Adri

## 1. Información general del documento

| Campo | Información |
|---|---|
| Nombre del sistema | Rincón de Adri |
| Tipo | Aplicación móvil y web para la gestión de un restaurante |
| Cliente | Restaurante Rincón de Adri |
| Responsable / autora | Luz Ángela Carvajal Hernández |
| Rol | Desarrolladora de software; estudiante del programa Tecnólogo en Análisis y Desarrollo de Software (ADSO), SENA |
| Repositorio | https://github.com/angelacarvajal414-code/proyecto_adri |
| Versión del backend | 1.1.0 |
| Versión del paquete backend | 1.0.0 |
| Versión de la aplicación Flutter | 1.0.0+3 |
| Fecha del documento | 25 de noviembre de 2026 |
| Estado | Manual técnico vigente del código disponible |

### Historial de revisiones recientes

| Fecha | Commit | Cambio |
|---|---|---|
| 24/11/2026 | `5dec036` | Arreglo de adicionales |
| 24/11/2026 | `a708a9e` | Ajuste visual en la palabra “Iniciando” |
| 24/11/2026 | `30bcffe` | Corrección del inicio de sesión con Google |
| 23/11/2026 | `1054b0e` | Ajustes en el chatbot |
| 20/11/2026 | `21259b7` | Archivo de solicitud de eliminación de cuenta |

## 2. Introducción, objetivo y alcance

Rincón de Adri es una aplicación de gestión gastronómica con roles diferenciados para clientes, administradores, cocina y meseros. Permite gestionar cuentas, autenticación, inventario, productos, categorías, adicionales, menú, pedidos, mesas, reseñas, recuperación de contraseña, reportes de retraso, chat y notificaciones por WhatsApp.

El manual está dirigido a desarrolladores, mantenedores, personal técnico y administradores del despliegue. Documenta la arquitectura, el modelo de datos disponible, la API Express, la aplicación Flutter, la configuración local y el proceso de despliegue Android.

No sustituye la documentación oficial de Flutter, Android, Supabase, Render, Cloudinary, Brevo, Google Cloud ni Meta. Tampoco contiene claves privadas, huellas de firma, identificadores personales ni datos reales de usuarios.

## 3. Requisitos técnicos

| Herramienta | Versión comprobada | Nota |
|---|---|---|
| Node.js | 24.19.0 | Entorno utilizado en la sesión de mantenimiento |
| npm | 11.17.0 | Administrador de paquetes del backend |
| Flutter | 3.47.8 | Canal stable |
| Dart | 3.13.7 | Incluido con Flutter |
| DevTools | 2.60.0 | Herramientas opcionales |
| Java/Kotlin | Java 17 / Kotlin 2.3.20 | Configuración Android |
| Android Gradle Plugin | 9.0.1 | Configuración de Android |
| Express | 5.2.1 | Framework del backend |

El SDK de Dart declarado en `frontend/pubspec.yaml` es `^3.12.2`. Android utiliza `compileSdk = flutter.compileSdkVersion`, `minSdk = flutter.minSdkVersion` y Java 17.

Android Studio y Xcode no están definidos con una versión exacta en el repositorio. Deben instalarse las versiones compatibles con el Flutter estable utilizado y los SDK de plataforma correspondientes.

### Servicios externos

- Supabase: base de datos PostgreSQL y API PostgREST.
- Render: alojamiento del backend Express.
- Cloudinary: almacenamiento de imágenes de productos.
- Brevo: envío de correos de recuperación.
- Google: autenticación con Google Sign-In y validación de ID tokens.
- Groq: proveedor del chatbot.
- Meta WhatsApp Business: envío de reportes de retraso y enlace de contacto.
- Socket.IO: actualizaciones en tiempo real.

## 4. Arquitectura del sistema

```text
Aplicación Flutter
  ├── Android
  ├── Web
  ├── iOS
  ├── Windows / Linux / macOS
  ▼
API Express en Render
  ├── Supabase PostgreSQL
  ├── Cloudinary
  ├── Brevo
  ├── Google Auth
  ├── Groq
  ├── WhatsApp Business
  └── Socket.IO
```

El flujo principal es: `App Flutter → API Express (Render) → Supabase + servicios externos`.

Flutter consume `https://rincon-de-adri.onrender.com` por defecto en Android, Web y compilaciones de lanzamiento; puede usar `http://localhost:3000` en desarrollo local o una URL configurada mediante `--dart-define=API_BASE_URL=...`.

## 5. Tecnologías y dependencias principales

| Área | Tecnología | Versión declarada | Uso |
|---|---|---|---|
| Backend | Express | ^5.2.1 | API REST |
| Backend | `@supabase/supabase-js` | ^2.116.0 | Acceso a Supabase |
| Backend | Cloudinary | ^1.41.3 | Gestión de imágenes |
| Backend | Multer / Cloudinary storage | ^2.0.2 / ^4.0.0 | Carga de archivos |
| Backend | JSON Web Token | ^9.0.3 | Sesiones autenticadas |
| Backend | Bcrypt | ^6.0.0 | Contraseñas |
| Backend | Brevo / Nodemailer | ^6.0.3 / ^9.1.1 | Correos |
| Backend | Google Auth Library | ^11.3.4 | Validación de Google ID token |
| Backend | Groq SDK | ^1.6.0 | Chatbot |
| Backend | Socket.IO | ^4.8.4 | Tiempo real |
| Backend | CORS / dotenv | ^2.8.6 / ^17.4.2 | Orígenes y entorno |
| Backend | Nodemon | ^3.1.14 | Recarga de desarrollo |
| Frontend | Flutter / Dart | 3.47.8 / 3.13.7 / SDK ^3.12.2 | Aplicación multiplataforma |
| Frontend | `http` | ^1.2.0 | Solicitudes HTTP |
| Frontend | `shared_preferences` | ^2.3.3 | Sesión local |
| Frontend | `google_sign_in` | ^7.2.0 | Inicio de sesión con Google |
| Frontend | `supabase_flutter` | ^2.5.0 | Integración Flutter-Supabase |
| Frontend | `socket_io_client` | ^3.0.2 | Cliente de tiempo real |
| Frontend | `image_picker` | ^1.1.2 | Selección de imágenes |
| Frontend | `url_launcher` | ^6.3.3 | Apertura de enlaces |
| Frontend | `pdfx` / `path_provider` | ^2.11.0 / ^2.1.6 | PDF y archivos |
| Frontend | `flutter_launcher_icons` / `flutter_lints` | ^0.14.4 / ^6.0.0 | Iconos y análisis |

## 6. Estructura del proyecto

```text
proyecto_adri/
├── backend/
│   ├── config/                 # Supabase y Cloudinary
│   ├── controllers/            # Lógica de las rutas
│   ├── middlewares/            # JWT y autorización por roles
│   ├── migrations/             # SQL de tablas, RLS y columnas
│   ├── models/                 # Acceso a tablas Supabase
│   ├── public/                 # Política de privacidad
│   ├── realtime/               # Hub Socket.IO
│   ├── routers/                # Declaración de endpoints
│   ├── services/               # Correo, WhatsApp y stock
│   ├── .env                    # Variables locales; no versionar
│   ├── index.js
│   ├── package.json
│   └── package-lock.json
├── frontend/
│   ├── android/
│   ├── assets/
│   ├── ios/
│   ├── lib/
│   │   ├── components/         # Widgets reutilizables
│   │   ├── pantallas/          # Interfaces por flujo
│   │   ├── services/           # API, sesión y servicios
│   │   ├── theme/
│   │   ├── chatbox.dart
│   │   └── main.dart
│   ├── linux/
│   ├── macos/
│   ├── web/
│   ├── windows/
│   ├── test/
│   ├── pubspec.yaml
│   └── pubspec.lock
├── README.md
├── CONEXION_BACKEND.md
└── MANUAL_TECNICO.md
```

## 7. Modelo de datos

El repositorio no incluye un diagrama entidad-relación completo. Las tablas principales se identifican por las consultas del backend y las migraciones SQL.

| Tabla | Campos principales identificados | Uso |
|---|---|---|
| `usuarios` | `id`, `nombre`, `correo`, `telefono`, `contraseña`, `rol`, `isverified`, `codigoverificacion`, `codigoVerificacionExpiracion`, `deleted_at` | Cuenta y autorización |
| `productos` | `id` o `id_producto`, `nombre`, `descripcion`, `precio`, `stock`, `stock_minimo`, `disponibilidad`, `imagen`, `categoria_id`, `es_insumo` | Catálogo e inventario |
| `categorias` | `id`, `nombre`, `tipo`, `imagen` | Clasificación |
| `menu` | `id`, `producto_id`, `disponible` | Productos publicados en el menú |
| `mesas` | `id`, `numero`, `estado` | Disponibilidad y asignación |
| `pedidos` | `id`, `usuario_id`, `mesa_id`, `estado`, `total`, `created_at` | Pedidos |
| `detalle_pedido` | `pedido_id`, `menu_id` o `producto_id`, `cantidad`, `precio` | Productos de un pedido |
| `pedido_adicional` | `pedido_id`, `detalle_pedido_id`, `adicional_id`, `cantidad` | Adicionales del pedido |
| `adicionales` | `id`, `nombre`, `descripcion`, `precio`, `stock`, `categoria_id`, `imagen` | Opciones adicionales |
| `resenas` | `id`, `usuario_id`, `producto_id`, `calificacion`, `comentario`, `created_at` | Opiniones |
| `recovery_codes` | `id_recuperacion`, `usuario_id`, `codigo`, `expires_at`, `usado` | Recuperación de contraseña |
| `reportes_retraso` | `id`, `order_id`, `user_id`, `user_name`, `reason`, `created_at` | Reportes de retraso |
| `mensajes_chat` | `id`, `sesion_id`, `rol`, `mensaje`, `created_at` | Historial del chatbot |
| `registros_pendientes` | Tabla histórica temporal | Flujo antiguo de registro; el flujo actual usa `usuarios` |

Relaciones principales: un usuario crea pedidos y reseñas; un pedido pertenece a una mesa y contiene detalles; los detalles pueden incluir adicionales; los productos pertenecen a categorías y pueden formar parte del menú.

### Migraciones

- `20261105_codigos_recuperacion.sql`
- `20261103_reportes_retraso.sql`
- `20261119_productos_es_insumo.sql`
- `20261121_borrado_logico_usuarios.sql`
- `20261124_adicionales_categoria_imagen.sql`

No es necesario volver a ejecutar el flujo antiguo `20261028_registros_pendientes.sql` en el flujo actual.

## 8. Documentación de la API

Base local: `http://localhost:3000`  
Base desplegada: `https://rincon-de-adri.onrender.com`

Las rutas protegidas usan `Authorization: Bearer <JWT>`.

| Método | Ruta | Protección / descripción |
|---|---|---|
| GET | `/health` | Estado HTTP de la API |
| GET | `/` | Estado y versión del backend |
| GET | `/privacidad` | Política de privacidad |
| POST | `/api/auth/register` | Registrar usuario |
| POST | `/api/auth/verificar-cuenta` | Verificar cuenta |
| POST | `/api/auth/reenviar-codigo` | Reenviar código |
| POST | `/api/auth/login` | Iniciar sesión |
| POST | `/api/auth/google` | Iniciar sesión o registrar con Google |
| GET | `/api/auth/perfil` | Perfil autenticado |
| POST | `/api/recuperar/forgot-password` | Solicitar recuperación |
| POST | `/api/recuperar/validate-code` | Validar código |
| POST | `/api/recuperar/verify-code` | Cambiar contraseña |
| GET | `/api/usuarios/` | Usuarios; administrador |
| GET | `/api/usuarios/:id` | Usuario; administrador |
| PUT | `/api/usuarios/:id` | Propietario o administrador |
| DELETE | `/api/usuarios/:id` | Anonimizar propia cuenta o cuenta administrada |
| GET | `/api/productos/` | Listar productos |
| GET | `/api/productos/inventario` | Productos no asociados al menú |
| GET | `/api/productos/disponibles` | Productos disponibles |
| GET | `/api/productos/:id` | Consultar producto |
| POST | `/api/productos/` | Crear producto con imagen |
| PUT | `/api/productos/:id` | Editar producto |
| DELETE | `/api/productos/:id` | Eliminar producto; administrador |
| PUT | `/api/productos/:id/stock` | Actualizar stock |
| PUT | `/api/productos/:id/disponibilidad` | Cambiar disponibilidad |
| POST | `/api/pedidos/` | Crear pedido autenticado |
| GET | `/api/pedidos/mis-pedidos` | Pedidos del usuario autenticado |
| GET | `/api/pedidos/` | Todos los pedidos; staff |
| GET | `/api/pedidos/:id` | Consultar pedido autenticado |
| PUT | `/api/pedidos/:id/estado` | Cambiar estado según rol |
| POST | `/api/resenas/` | Crear reseña |
| GET | `/api/resenas/` | Listar reseñas |
| GET | `/api/resenas/mis-resenas` | Reseñas propias |
| GET | `/api/resenas/producto/:id_producto` | Reseñas de un producto |
| GET | `/api/resenas/:id` | Consultar reseña |
| PUT | `/api/resenas/:id` | Editar reseña |
| DELETE | `/api/resenas/:id` | Eliminar reseña |
| GET | `/api/mesas/` | Listar mesas |
| GET | `/api/mesas/:id` | Consultar mesa |
| POST | `/api/mesas/` | Crear mesa |
| PUT | `/api/mesas/:id` | Editar mesa |
| DELETE | `/api/mesas/:id` | Eliminar mesa |
| POST | `/api/menu/` | Crear elemento del menú |
| GET | `/api/menu/` | Listar menú |
| GET | `/api/menu/disponibles` | Listar disponibles |
| GET | `/api/menu/:id` | Consultar elemento |
| PUT | `/api/menu/:id` | Editar elemento |
| DELETE | `/api/menu/:id` | Eliminar elemento |
| POST | `/api/categorias/` | Crear categoría |
| GET | `/api/categorias/` | Listar categorías |
| GET | `/api/categorias/:id` | Consultar categoría |
| PUT | `/api/categorias/:id` | Editar categoría |
| DELETE | `/api/categorias/:id` | Eliminar categoría |
| POST | `/api/adicionales/` | Crear adicional |
| GET | `/api/adicionales/` | Listar adicionales |
| GET | `/api/adicionales/:id` | Consultar adicional |
| PUT | `/api/adicionales/:id` | Editar adicional |
| DELETE | `/api/adicionales/:id` | Eliminar adicional |
| POST | `/api/chat/` | Enviar mensaje al chatbot |
| GET | `/api/chat/historial/:sesionId` | Consultar historial |
| POST | `/api/orders/report-delay` | Reportar retraso autenticado |

No existe Swagger/OpenAPI en el repositorio. `CONEXION_BACKEND.md` y los comentarios dentro de las rutas sirven como documentación secundaria.

## 9. Seguridad

### Autenticación

- El registro y el login producen un JWT propio mediante `jsonwebtoken`.
- Las rutas protegidas leen `Authorization: Bearer <token>`.
- El backend verifica firma y expiración con `JWT_SECRET`.
- También verifica que el usuario siga activo consultando `usuarios`.
- Google Sign-In entrega un ID token al backend; `google-auth-library` valida firma y audiencia.
- El login con Google no crea una sesión de Supabase Auth; crea o recupera el usuario y devuelve el JWT propio.
- Flutter persiste el JWT y el usuario en `SharedPreferences`.

### Roles

- `cliente`
- `administrador`
- `admin`, aceptado como alias administrativo en varias rutas
- `mesero`
- `cocina`

El frontend normaliza `admin` a `administrador` y `cocinero` a `cocina`.

### RLS y claves

- El backend utiliza una clave secreta de servidor de Supabase.
- Esa clave no debe colocarse en Flutter, Git ni documentación.
- Las migraciones activan RLS en `recovery_codes` y `reportes_retraso`, revocan acceso público y conceden acceso a `service_role`.
- El cliente Flutter no utiliza la clave secreta de Supabase para operaciones administrativas.
- Google, Brevo, Cloudinary y WhatsApp deben usar sus credenciales desde el entorno del backend.
- Un keystore Android puede contener alias, contraseñas y ruta local. Debe mantenerse fuera del repositorio.
- Si una clave se expone, debe revocarse y sustituirse inmediatamente.

## 10. Configuración y variables de entorno

### Backend

| Variable | Uso |
|---|---|
| `PORT` | Puerto HTTP; Render lo proporciona automáticamente |
| `SUPABASE_URL` | URL del proyecto Supabase |
| `SUPABASE_SERVICE_ROLE_KEY` | Clave secreta de servidor preferida |
| `SUPABASE_KEY` | Compatibilidad únicamente con clave válida de servidor |
| `JWT_SECRET` | Firma y validación de los JWT propios |
| `CLOUDINARY_CLOUD_NAME` | Cuenta de Cloudinary |
| `CLOUDINARY_API_KEY` | API key de Cloudinary |
| `CLOUDINARY_API_SECRET` | API secret de Cloudinary |
| `BREVO_API_KEY` | API key de Brevo |
| `EMAIL_FROM_USER` | Remitente verificado preferido |
| `EMAIL_USER` | Remitente alternativo |
| `EMAIL_FROM_NAME` | Nombre visible del remitente |
| `GOOGLE_CLIENT_ID` | Audiencia web usada por Google |
| `GOOGLE_ANDROID_CLIENT_ID` | Audiencia Android alternativa |
| `GOOGLE_CLIENT_IDS` | Lista adicional de audiencias separadas por comas |
| `GROQ_API_KEY` | Acceso al proveedor del chatbot |
| `WHATSAPP_PHONE_ID` | ID del teléfono de WhatsApp Business |
| `WHATSAPP_ACCESS_TOKEN` | Token de Meta |
| `ADMIN_PHONE_NUMBER` | Número del administrador, con código de país |

### Flutter

| Variable | Uso |
|---|---|
| `API_BASE_URL` | Origen remoto o local del backend |
| `GOOGLE_WEB_CLIENT_ID` | OAuth web usado como `serverClientId` |
| `GOOGLE_IOS_CLIENT_ID` | OAuth nativo para iOS |

No incluir valores reales de claves privadas en archivos versionados ni respuestas compartidas.

## 11. Instalación local y despliegue

### Backend local

```powershell
cd backend
npm install
npm run dev
```

El servidor queda en `http://localhost:3000`.

```powershell
npm start
```

Inicia sin Nodemon.

### Flutter local

```powershell
cd frontend
flutter pub get
flutter run
```

Desde Web con backend local:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
```

Desde el emulador Android:

```powershell
flutter run -d android --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

### Despliegue en Render

1. Crear o abrir el servicio web.
2. Configurar raíz del servicio en `backend`.
3. Comando de instalación: `npm install`.
4. Comando de inicio: `npm start`.
5. Definir las variables de entorno en Render.
6. Desplegar y comprobar `GET /health`.
7. Comprobar `GET /` y una función que utilice Supabase.

Backend desplegado: `https://rincon-de-adri.onrender.com`.

### Generar Android App Bundle

1. Configurar `frontend/android/key.properties` con los datos locales del keystore.
2. Mantener el archivo JKS fuera del repositorio.
3. Registrar las huellas SHA-1 necesarias en Google Cloud.
4. Ejecutar el proceso desde `frontend`.

```powershell
cd frontend
flutter pub get
flutter build appbundle --release
```

Para indicar la API remota:

```powershell
flutter build appbundle --release --dart-define=API_BASE_URL=https://rincon-de-adri.onrender.com
```

El artefacto se genera en `frontend/build/app/outputs/bundle/release/app-release.aab`.

## 12. Mantenimiento

### Agregar una función

1. Actualizar o crear una migración en `backend/migrations/`.
2. Agregar o modificar el modelo en `backend/models/`.
3. Implementar la lógica en `backend/controllers/`.
4. Declarar la ruta en `backend/routers/`.
5. Agregar autorización mediante `verificarToken` y `verificarRol` cuando corresponda.
6. Crear el servicio o widget necesario en `frontend/lib/services/` y `frontend/lib/components/`.
7. Agregar la pantalla en `frontend/lib/pantallas/`.
8. Registrar navegación, sesión y permisos.
9. Ejecutar análisis y pruebas.
10. Documentar variables, migraciones y endpoints nuevos.

### Errores conocidos

| Síntoma | Diagnóstico y solución |
|---|---|
| Backend no inicia por Supabase | Confirmar `SUPABASE_URL` y una clave secreta válida |
| `PGRST205` | Confirmar que las tablas existan en el proyecto Supabase usado por el backend |
| Error 401 | Revisar formato `Bearer`, validez del JWT y `JWT_SECRET` |
| Error 403 | Revisar el rol exacto del usuario |
| Cuenta eliminada o usuario inexistente | Revisar `deleted_at` y el borrado lógico |
| Android no conecta a localhost | Usar `10.0.2.2:3000` o una URL alcanzable por el dispositivo |
| Google no devuelve ID token | Revisar `GOOGLE_WEB_CLIENT_ID`, OAuth web y huellas SHA-1 |
| Brevo rechaza correo | Revisar remitente verificado y `BREVO_API_KEY` |
| Cloudinary rechaza imagen | Revisar las tres variables Cloudinary |
| Render no responde inicialmente | Esperar el arranque y usar `/health` |
| Keystore no funciona | Confirmar ruta, alias y contraseñas locales |

### Logs

- Backend local: consola donde se ejecutó `npm run dev`.
- Render: panel del servicio → Logs.
- Flutter: consola de `flutter run`.
- Android: Logcat de Android Studio.
- Supabase: Logs y SQL Editor del proyecto.
- Cloudinary, Brevo, Google y Meta: paneles administrativos respectivos.

No registrar API keys, JWT, ID tokens ni datos sensibles en logs o capturas.

## 13. Glosario y anexos

| Término | Significado |
|---|---|
| AAB | Android App Bundle; formato de publicación para Google Play |
| API | Interfaz del backend Express |
| JWT | JSON Web Token usado para autenticar solicitudes |
| RLS | Row Level Security de PostgreSQL/Supabase |
| Rol | Perfil que determina la navegación y permisos |
| Keystore | Contenedor de claves utilizadas para firmar Android |
| `dart-define` | Variable compilada que Flutter recibe al ejecutar o construir |
| Service role | Clave de servidor que tiene privilegios backend en Supabase |

### Enlaces

- Repositorio: https://github.com/angelacarvajal414-code/proyecto_adri
- Backend desplegado: https://rincon-de-adri.onrender.com
- Estado local: http://localhost:3000
- Documentación de conexión: `CONEXION_BACKEND.md`
- README principal: `README.md`

Los enlaces de paneles administrativos de Render, Supabase, Cloudinary, Brevo, Google Cloud y Meta deben agregarse al entorno privado del equipo.