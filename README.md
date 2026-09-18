# Rincon de Adri

## 1. Descripción breve del proyecto

Rincon de Adri es una aplicación para la gestión de un restaurante. Permite administrar usuarios, autenticación, productos, categorías, menú, adicionales, pedidos, mesas, reseñas, recuperación de contraseña y conversaciones con un chatbot. El backend se conecta con Supabase y utiliza Cloudinary para almacenar imágenes de productos.

## 2. Stack tecnológico

- JavaScript
- Node.js
- Express
- Supabase y Supabase JS
- Cloudinary
- Multer y Multer Storage Cloudinary
- JSON Web Token (JWT)
- Bcrypt
- Nodemailer y Brevo
- Google Auth Library
- Groq SDK
- Dotenv
- CORS
- Nodemon
- Flutter para el frontend

## 3. Características del proyecto

El backend contiene los siguientes módulos y rutas:

### Usuarios: `/api/usuarios`

- `GET /api/usuarios/`: listar usuarios.
- `GET /api/usuarios/:id`: obtener un usuario por ID.
- `PUT /api/usuarios/:id`: actualizar un usuario.
- `DELETE /api/usuarios/:id`: eliminar un usuario.

### Autenticación: `/api/auth`

- `POST /api/auth/register`: registrar un usuario.
- `POST /api/auth/verificar-cuenta`: verificar una cuenta.
- `POST /api/auth/login`: iniciar sesión.
- `POST /api/auth/google`: iniciar sesión o registrarse con Google.
- `GET /api/auth/perfil`: consultar el perfil autenticado.

### Productos: `/api/productos`

- `GET /api/productos/`: listar productos.
- `GET /api/productos/disponibles`: listar productos disponibles.
- `GET /api/productos/:id`: obtener un producto por ID.
- `POST /api/productos/`: crear un producto.
- `PUT /api/productos/:id`: editar un producto.
- `PUT /api/productos/:id/stock`: actualizar el stock.
- `PUT /api/productos/:id/disponibilidad`: cambiar la disponibilidad.

### Pedidos: `/api/pedidos`

- `POST /api/pedidos/`: crear un pedido.
- `GET /api/pedidos/mis-pedidos`: listar los pedidos del usuario autenticado.
- `GET /api/pedidos/`: listar todos los pedidos.
- `GET /api/pedidos/:id`: obtener un pedido por ID.
- `PUT /api/pedidos/:id/estado`: actualizar el estado de un pedido.

### Reseñas: `/api/resenas`

- `POST /api/resenas/`: crear una reseña.
- `GET /api/resenas/`: listar reseñas.
- `GET /api/resenas/mis-resenas`: listar las reseñas propias.
- `GET /api/resenas/producto/:id_producto`: listar reseñas de un producto.
- `GET /api/resenas/:id`: obtener una reseña por ID.
- `PUT /api/resenas/:id`: actualizar una reseña.
- `DELETE /api/resenas/:id`: eliminar una reseña.

### Recuperación de contraseña: `/api/recuperar`

- `POST /api/recuperar/forgot-password`: solicitar código de recuperación.
- `POST /api/recuperar/verify-code`: verificar el código y cambiar la contraseña.

### Chatbot: `/api/chat`

- `POST /api/chat/`: enviar un mensaje al chatbot.
- `GET /api/chat/historial/:sesionId`: consultar el historial de una sesión.

### Mesas: `/api/mesas`

- `GET /api/mesas/`: listar mesas.
- `GET /api/mesas/:id`: obtener una mesa por ID.
- `POST /api/mesas/`: crear una mesa.
- `PUT /api/mesas/:id`: actualizar una mesa.
- `DELETE /api/mesas/:id`: eliminar una mesa.

### Menú: `/api/menu`

- `POST /api/menu/`: agregar un producto al menú.
- `GET /api/menu/`: listar elementos del menú.
- `GET /api/menu/disponibles`: listar elementos disponibles.
- `GET /api/menu/:id`: obtener un elemento del menú por ID.
- `PUT /api/menu/:id`: actualizar un elemento del menú.
- `DELETE /api/menu/:id`: eliminar un elemento del menú.

### Categorías: `/api/categorias`

- `POST /api/categorias/`: crear una categoría.
- `GET /api/categorias/`: listar categorías.
- `GET /api/categorias/:id`: obtener una categoría por ID.
- `PUT /api/categorias/:id`: actualizar una categoría.
- `DELETE /api/categorias/:id`: eliminar una categoría.

### Adicionales: `/api/adicionales`

- `POST /api/adicionales/`: crear un adicional.
- `GET /api/adicionales/`: listar adicionales.
- `GET /api/adicionales/:id`: obtener un adicional por ID.
- `PUT /api/adicionales/:id`: actualizar un adicional.
- `DELETE /api/adicionales/:id`: eliminar un adicional.

### Estado del servidor

- `GET /`: verificar que el backend está en línea.

Las rutas protegidas utilizan autenticación mediante token Bearer. Algunas rutas también requieren permisos de administrador, mesero o cocina.

## 4. Instalación y configuración

### Descargar el repositorio

Clonar el proyecto desde GitHub:

```bash
git clone https://github.com/angelacarvajal414-code/proyecto_adri.git
cd proyecto_adri
```

### Configurar el proyecto en Visual Studio Code

Abrir la carpeta del proyecto en Visual Studio Code. También se puede ejecutar desde la terminal:

```bash
code .
```

La carpeta `backend` contiene la API y la carpeta `frontend` contiene la aplicación Flutter.

### Instalar las dependencias del backend

Desde la raíz del proyecto, ingresar al backend y ejecutar:

```bash
cd backend
npm install
```

Este comando instala todas las dependencias declaradas en `package.json`, incluyendo las dependencias de producción y las dependencias de desarrollo como Nodemon. El archivo `package-lock.json` conserva las versiones instaladas.

### Instalar las dependencias del frontend

Para instalar las dependencias de Flutter, desde la raíz del proyecto ejecutar:

```bash
cd frontend
flutter pub get
```

### Configurar el archivo `.env`

Crear un archivo `.env` dentro de la carpeta `backend`. Este archivo debe mantenerse privado y no debe publicarse en GitHub.

Usar las variables requeridas por el proyecto:

```env
PORT=3000
SUPABASE_URL=tu_url_de_supabase
SUPABASE_KEY=tu_clave_de_supabase
CLOUDINARY_CLOUD_NAME=tu_cloud_name
CLOUDINARY_API_KEY=tu_api_key
CLOUDINARY_API_SECRET=tu_api_secret
JWT_SECRET=tu_secreto_jwt
GOOGLE_CLIENT_ID=tu_client_id_de_google
GROQ_API_KEY=tu_clave_de_groq
```

Reemplazar cada valor de ejemplo por las credenciales reales de Supabase, Cloudinary, JWT, Google y Groq. Si los servicios de correo requieren variables adicionales, agregarlas con los nombres utilizados en los servicios de correo del proyecto.

Las variables `SUPABASE_URL` y `SUPABASE_KEY` son necesarias para iniciar la conexión con Supabase. La variable `PORT` es opcional, ya que el backend utiliza el puerto `3000` por defecto.

## 5. Comando para ejecutar el proyecto

Desde la carpeta `backend`, ejecutar:

```bash
npm run dev
```

El comando ejecuta el servidor con Nodemon. Si funciona correctamente, debe aparecer un mensaje similar a:

```text
Servidor corriendo en http://localhost:3000
```

El backend estará disponible en:

```text
http://localhost:3000
```

La dirección correcta utiliza `http://localhost:3000`; `https://localhots:3000` contiene errores de protocolo y escritura.

## 6. Estructura del proyecto

```text
proyecto_adri/
│
├── backend/
│   │
│   ├── config/
│   │   ├── cloudinary.js
│   │   └── supabase.js
│   │
│   ├── controllers/
│   │   ├── adicional-controller.js
│   │   ├── auth-controller.js
│   │   ├── categoria-controller.js
│   │   ├── chatbot-controller.js
│   │   ├── googleauth-controller.js
│   │   ├── menu-controller.js
│   │   ├── mesas-controller.js
│   │   ├── pedidos-controller.js
│   │   ├── producto-controller.js
│   │   ├── recuperar-controller.js
│   │   ├── resena-controller.js
│   │   └── usuarios-controller.js
│   │
│   ├── middlewares/
│   │   └── auth.js
│   │
│   ├── models/
│   │   ├── adicional-model.js
│   │   ├── categoria-model.js
│   │   ├── detalle-adicional-model.js
│   │   ├── detalle-pedido-model.js
│   │   ├── menu-model.js
│   │   ├── mesas-model.js
│   │   ├── pedido-model.js
│   │   ├── producto-model.js
│   │   ├── recuperar-model.js
│   │   ├── resena-model.js
│   │   └── user-model.js
│   │
│   ├── routers/
│   │   ├── adicionales.js
│   │   ├── auth.js
│   │   ├── categorias.js
│   │   ├── chatRouters.js
│   │   ├── menu.js
│   │   ├── mesas.js
│   │   ├── pedidos.js
│   │   ├── productos.js
│   │   ├── recuperar.js
│   │   ├── resena.js
│   │   └── usuarios.js
│   │
│   ├── services/
│   │   └── emailServices.js
│   │
│   ├── .env
│   ├── .gitignore
│   ├── index.js
│   ├── package.json
│   └── package-lock.json
│
├── frontend/
│   ├── assets/
│   ├── lib/
│   │   ├── chatbox.dart
│   │   ├── login.dart
│   │   └── main.dart
│   ├── test/
│   ├── android/
│   ├── ios/
│   ├── linux/
│   ├── macos/
│   ├── web/
│   ├── windows/
│   ├── pubspec.yaml
│   └── pubspec.lock
│
└── README.md
```

## 7. Autores

**Luz Angela Carvajal Hernandez**

Cargo: Desarrolladora de software.

Nivel de estudio: Estudiante del SENA del programa Tecnólogo en Análisis y Desarrollo de Software (ADSO).
