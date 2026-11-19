import { Router } from "express";
import { upload } from "../config/cloudinary.js"; // Importa tu configuración de Multer
import {
    crear,
    listarProductos,
    listarInventario,
    listarDisponibles,
    obtenerProducto,
    editarProducto,
    eliminarProducto,
    actualizarStock,
    cambiarDisponibilidad
} from "../controllers/producto-controller.js";
import {
    verificarToken,
    verificarRol
} from "../middlewares/auth.js";

const router = Router();

// ==========================================
// RUTAS DE CONSULTA (GET)
// ==========================================

// Obtener todos los productos (Vista Admin/General)
router.get("/", listarProductos);

// Productos de inventario que aún no forman parte del menú.
router.get("/inventario", listarInventario);

// Obtener solo productos disponibles con stock > 0 (Vista Cliente / Catálogo)
router.get("/disponibles", listarDisponibles);

// Obtener un producto por su ID
router.get("/:id", obtenerProducto);

// ==========================================
// RUTAS DE CREACIÓN Y EDICIÓN (POST / PUT)
// ==========================================

// Crear producto (recibe FormData con imagen campo "imagen")
router.post("/", upload.single("imagen"), crear);

// Editar datos generales de un producto (opcionalmente recibe imagen nueva)
router.put("/:id", upload.single("imagen"), editarProducto);

// Eliminar un producto (incluidos los insumos de inventario).
router.delete(
    "/:id",
    verificarToken,
    verificarRol("administrador", "admin"),
    eliminarProducto
);

// Actualizar solo el stock de un producto
router.put("/:id/stock", actualizarStock);

// Cambiar solo la disponibilidad (true/false) de un producto
router.put("/:id/disponibilidad", cambiarDisponibilidad);

export default router;



// ============================================================
// PRODUCTOS
// ============================================================


// GET - Obtener todos los productos
// URL: http://localhost:3000/api/productos
// Body: No requiere.
//
// No requiere autenticación.


// GET - Obtener productos disponibles
// URL: http://localhost:3000/api/productos/disponibles
// Body: No requiere.
//
// Devuelve productos disponibles y con stock mayor a 0.


// GET - Obtener producto por ID
// URL: http://localhost:3000/api/productos/:id
// Ejemplo: http://localhost:3000/api/productos/ID_PRODUCTO
// Body: No requiere.


// POST - Crear producto
// URL: http://localhost:3000/api/productos          
// Body: Form-data
//
// Campos:
//
// nombre: Bandeja Paisa
// descripcion: Bandeja paisa tradicional
// precio: 25000
// stock: 20
// stock_minimo: 5
// disponibilidad: true
// imagen: seleccionar archivo
//
// La imagen se envía mediante el campo "imagen".
// No requiere autenticación actualmente.
// inserta una imagen descargada de forma local


// PUT - Editar producto
// URL: http://localhost:3000/api/productos/:id
// Ejemplo: http://localhost:3000/api/productos/ID_PRODUCTO
// Body: Form-data
//
// Campos opcionales:
//
// nombre
// descripcion
// precio
// stock
// stock_minimo
// disponibilidad
// imagen
//
// La imagen se envía mediante el campo "imagen".
// modifica el tipo de texto de "Text" a "File" para poder agregar la imagen que descargaste en tu computador


// PUT - Actualizar stock
// URL: http://localhost:3000/api/productos/:id/stock
// Ejemplo: http://localhost:3000/api/productos/ID_PRODUCTO
// Body: JSON
//
// {
//     "stock": 20
// }
//
// No requiere autenticación actualmente.


// PUT - Cambiar disponibilidad
// URL: http://localhost:3000/api/productos/:id/disponibilidad
// Ejemplo: http://localhost:3000/api/productos/ID_PRODUCTO
// Body: JSON
//
// {
//     "disponibilidad": true
// }
//
// No requiere autenticación actualmente.
