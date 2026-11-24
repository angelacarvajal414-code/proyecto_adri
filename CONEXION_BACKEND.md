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
| Android emulador (debug y release) | `https://rincon-de-adri.onrender.com` |
| Flutter Web (debug y release) | `https://rincon-de-adri.onrender.com` |
| iOS / Desktop (debug) | `http://localhost:3000` |
| iOS / Desktop (release) | `https://rincon-de-adri.onrender.com` |
| Dispositivo físico | Cambia `ApiService.overrideBaseUrl` |

Android y Flutter Web usan Render por defecto, incluso en debug. Para que Web
use un backend local, define `API_BASE_URL` como `http://localhost:3000`; para
usar un backend local desde el emulador Android, usa `http://10.0.2.2:3000`.
Para seleccionar otra URL, define `API_BASE_URL` al ejecutar o compilar:

```powershell
cd frontend
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000
flutter run -d android --dart-define=API_BASE_URL=http://10.0.2.2:3000
flutter build apk --dart-define=API_BASE_URL=https://rincon-de-adri.onrender.com
```

La misma opción funciona con otros destinos Flutter.
`API_BASE_URL` debe ser solo el origen (sin `/api` al final); las rutas ya
incluyen `/api`. También puedes configurar `ApiService.overrideBaseUrl` en
tiempo de ejecución.

Ejemplo dispositivo físico (misma WiFi):

```dart
// En main.dart, antes de runApp:
ApiService.overrideBaseUrl = 'http://192.168.1.10:3000';
```

## 2.1 Verificar Render

El servicio configurado responde en `https://rincon-de-adri.onrender.com`.
Comprueba `GET /health` (debe devolver `ok`) y `GET /` (debe indicar que está
en línea). En Render, el directorio raíz del servicio debe ser `backend`, el
comando de instalación `npm install` y el comando de inicio `npm start`. El
servidor escucha el puerto que Render entrega mediante `PORT`.

Configura las variables en **Render → Environment**, nunca en Flutter ni en el
repositorio:

- Necesarias para arrancar: `SUPABASE_URL` y `SUPABASE_SERVICE_ROLE_KEY`
  (también se acepta la variable heredada `SUPABASE_KEY` si contiene una clave
  de servidor válida).
- Necesaria para autenticar usuarios: `JWT_SECRET`.
- Según las funciones que se utilicen: `CLOUDINARY_CLOUD_NAME`,
  `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET`, `GROQ_API_KEY`,
  `GOOGLE_CLIENT_ID`, `BREVO_API_KEY` y `EMAIL_FROM_USER` (o `EMAIL_USER`).
- Para las funciones de WhatsApp: `WHATSAPP_PHONE_ID`,
  `WHATSAPP_ACCESS_TOKEN` y `ADMIN_PHONE_NUMBER`.

Tras cambiar variables, reinicia o vuelve a desplegar el servicio. `GET /health`
confirma que el proceso responde, pero no sustituye la verificación de una
función concreta; las rutas administrativas requieren un token y pueden
responder `401` si se consultan sin iniciar sesión.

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

El inventario usa `GET /api/productos/inventario`, que devuelve productos que
no están asociados al menú. Desde Flutter también se pueden crear artículos
con stock y mínimo de alerta (`POST /api/productos`) y actualizar ambos valores
con `PUT /api/productos/:id`. Los artículos creados desde inventario quedan
inactivos y no se agregan automáticamente al menú.

## Chatbot

El endpoint `POST /api/chat/` acepta `message` o `mensaje` en el JSON. Para
probarlo en Postman, usa `http://localhost:3000/api/chat/`, selecciona **Body →
raw → JSON** y envía:

```json
{
  "message": "Hola, ¿qué platos tienen disponibles?"
}
```

El backend necesita `GROQ_API_KEY` configurada en `backend/.env` o en las
variables del entorno desplegado. Si falla el proveedor, el servidor registra
un diagnóstico sin mostrar la clave y la aplicación muestra el detalle devuelto
por la API. No compartas ni publiques la clave.
La consulta del catálogo usa `productos.id_producto`, `nombre`, `descripcion` y
`precio`, según el esquema que utiliza el resto del backend.
El saludo del chat ofrece las opciones rápidas `VER_MENU_DIA` y
`HABLAR_CON_ADMINISTRADOR`. La primera consulta el menú disponible en Supabase;
la segunda devuelve el botón de WhatsApp cuando `ADMIN_PHONE_NUMBER` está
configurado. Al seleccionar una opción, Flutter muestra su etiqueta y envía el
payload al backend.

## 5. Verificación de cuentas

El registro guarda la cuenta sin verificar directamente en `public.usuarios`.
Para este flujo ya no se necesita la migración antigua
`backend/migrations/20261028_registros_pendientes.sql`, que corresponde al
almacenamiento temporal y la función del flujo anterior. La tabla `usuarios`
debe incluir las columnas usadas por el backend para el registro y la
verificación: `nombre`, `correo`, `telefono`, `contraseña`, `rol`, `isverified`,
`codigoverificacion` y `"codigoVerificacionExpiracion"`.

Para habilitar los filtros de cuentas activas y el borrado lógico, ejecuta
`backend/migrations/20261121_borrado_logico_usuarios.sql` en el SQL Editor del
mismo proyecto de Supabase que usa el backend. Esta migración agrega la columna
`deleted_at` a `public.usuarios`.

Si aparece `PGRST205`, confirma que `public.usuarios` exista en el mismo
proyecto de Supabase cuya URL usa el backend. Si aparece un error de permisos,
revisa que el backend use una clave de servidor con acceso de escritura.
Configura `SUPABASE_SERVICE_ROLE_KEY` en el backend con una clave secreta de
servidor (`sb_secret_...` o el JWT cuyo rol sea `service_role`), obtenida desde
**Supabase → Project Settings → API Keys → Secret keys**. Por compatibilidad,
`SUPABASE_KEY` se acepta solo si también es una clave de servidor. Si el backend
muestra que falta o no es válida la clave, no reemplaces esta variable por la
clave `publishable`/`anon`: crea o copia una clave secreta de servidor y
configúrala en `backend/.env` y en **Environment** de Render; después reinicia
el backend. Nunca pongas esta clave en Flutter.

Si una captura o registro compartido expuso claves privadas, revócalas en sus
respectivos proveedores y configura reemplazos nuevos. No compartas los
reemplazos por chat ni los agregues al repositorio.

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

## 8. Reportar retrasos de pedidos por WhatsApp

Configura estas variables en `backend/.env` con los datos de WhatsApp Business
de Meta. El teléfono del administrador debe incluir el código de país, sin `+`
ni espacios. `ADMIN_PHONE_NUMBER` también se utiliza para generar el botón de
contacto directo de WhatsApp dentro del chat:

```env
WHATSAPP_PHONE_ID=ID_DEL_TELEFONO_DE_WHATSAPP_BUSINESS
WHATSAPP_ACCESS_TOKEN=TOKEN_DE_ACCESO_DE_META
ADMIN_PHONE_NUMBER=573132672986
```

Antes de habilitar el endpoint `POST /api/orders/report-delay`, ejecuta
`backend/migrations/20261103_reportes_retraso.sql` en el SQL Editor de Supabase.
El endpoint requiere un token Bearer, comprueba que el usuario autenticado sea
el propietario del pedido y guarda el mensaje en `reportes_retraso` antes de
enviar la plantilla `notificacion_retraso` por WhatsApp. El cliente envía el
contenido como `message`; el backend también admite `reason` para otros
consumidores.

## 9. Inicio de sesión con Google

El inicio de sesión usa `google_sign_in` 7.x. En Android e iOS, configura el
cliente OAuth de tipo **Aplicación web** como `serverClientId`; no uses el
client ID de Android allí. El mismo ID web debe estar en `GOOGLE_CLIENT_ID` en
`backend/.env`, porque el backend lo compara con la audiencia del ID token.
En Flutter se configura una sola variable, `GOOGLE_WEB_CLIENT_ID`, para evitar
que el ID del cliente servidor y el de backend queden desincronizados.

En Android, el flujo del frontend con `google_sign_in` 7.x es:

```dart
const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
await GoogleSignIn.instance.initialize(
  serverClientId: googleWebClientId, // ID OAuth de tipo Aplicación web
);
final googleUser = await GoogleSignIn.instance.authenticate();
final idToken = googleUser.authentication.idToken;
if (idToken == null || idToken.isEmpty) {
  throw StateError('Google no devolvió un ID token; revisa los client IDs OAuth.');
}

final response = await http.post(
  Uri.parse('$apiBaseUrl/api/auth/google'),
  headers: {'Content-Type': 'application/json'},
  body: jsonEncode({'idToken': idToken}),
);
```

El proyecto ya realiza este intercambio en `Iniciosesion`: `idToken` se envía
a `POST /api/auth/google`; el controlador valida firma y audiencia con
`google-auth-library`, busca o registra al usuario en Supabase y devuelve el
JWT propio de la aplicación. Esto no crea una sesión de Supabase Auth. Para
este endpoint no envíes el access token: el ID token es la credencial que el
backend valida.

En `google_sign_in` 7.x el access token se solicita por separado y solo hace
falta si la app va a llamar una API de Google. Después de autenticar, se obtiene
con scopes autorizados explícitamente:

```dart
final authorization = await googleUser.authorizationClient.authorizeScopes(
  const ['https://www.googleapis.com/auth/userinfo.email'],
);
final accessToken = authorization.accessToken;
```

Esta llamada puede mostrar una solicitud adicional de consentimiento. Solicita
únicamente los scopes que la API realmente necesita y no registres ni compartas
tokens en logs. Para el endpoint de login, envía solo `idToken`.

En web, registra el origen de la app (por ejemplo, `http://localhost:8769` en
desarrollo) como origen JavaScript autorizado del cliente OAuth.

Para Android, en Google Cloud Console crea un cliente OAuth de tipo Android
con el application ID `com.example.rincon_de_adri` (el valor de `applicationId`
en `frontend/android/app/build.gradle.kts`) y la huella SHA-1 correspondiente.
Obtén las huellas locales desde PowerShell:

```powershell
cd frontend
.\android\gradlew signingReport
```

Registra al menos la huella SHA-1 de debug para desarrollo y la de release para
producción. Si distribuyes mediante Google Play, registra también la huella del
certificado de **Play App Signing** (no solo la del keystore de subida). Todos
los clientes OAuth (Android y Aplicación web) deben pertenecer al mismo
proyecto de Google Cloud y la pantalla de consentimiento debe estar configurada.

En iOS/macOS, además del ID web del servidor, configura el ID OAuth nativo de
iOS y el URL scheme `REVERSED_CLIENT_ID` que Google proporciona en
`ios/Runner/Info.plist`:

```powershell
flutter run -d ios --dart-define="GOOGLE_IOS_CLIENT_ID=ID_IOS_DE_GOOGLE"
```

Para otro entorno, pasa `--dart-define="GOOGLE_WEB_CLIENT_ID=ID_WEB_DE_GOOGLE"`
al comando de ejecución o build. Los client IDs son identificadores públicos,
no secretos. Nunca incluyas la API key de Google ni la clave JWT en Flutter.
Después de cambiar `GOOGLE_CLIENT_ID` en el backend, reinicia o vuelve a
desplegar el servidor.

## 10. Recuperación de contraseña por correo

Antes de habilitar la recuperación, ejecuta
`backend/migrations/20261105_codigos_recuperacion.sql` en el SQL Editor del
mismo proyecto de Supabase que usa el backend. La migración crea
`recovery_codes`, que almacena los códigos por usuario y su vencimiento.

El backend envía los códigos con la API de Brevo. Configura en `backend/.env`
una API key activa y una dirección remitente verificada en Brevo:

```env
BREVO_API_KEY=tu_api_key_de_brevo
EMAIL_FROM_USER=remitente-verificado@tudominio.com
EMAIL_FROM_NAME=El Rincón de Adri
```

Si `EMAIL_FROM_USER` está vacío o no tiene formato de correo, el backend usa
`EMAIL_USER` como remitente alternativo. La dirección elegida debe estar
verificada en Brevo. Después de cambiar estas variables, reinicia o vuelve a
desplegar el backend. Los errores HTTP de recuperación ahora indican si Brevo
rechazó el envío o si falta configuración; el detalle técnico se registra en
la consola del servidor sin imprimir la API key.
