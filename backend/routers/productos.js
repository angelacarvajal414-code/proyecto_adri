import { Router } from "express";
import { upload } from "../config/cloudinary.js"; // Importa tu configuración de Multer
import {
    crear,
    listarProductos,
    listarDisponibles,
    obtenerProducto,
    editarProducto,
    actualizarStock,
    cambiarDisponibilidad
} from "../controllers/producto-controller.js";

const router = Router();

// ==========================================
// RUTAS DE CONSULTA (GET)
// ==========================================

// Obtener todos los productos (Vista Admin/General)
router.get("/", listarProductos);

// Obtener solo productos disponibles con stock > 0 (Vista Cliente / Catálogo)
router.get("/disponibles", listarDisponibles);

// Obtener un producto por su ID
router.get("/:id", obtenerProducto);

// ==========================================
// RUTAS DE CREACIÓN Y EDICIÓN (POST / PATCH / PUT)
// ==========================================

// Crear producto (recibe FormData con imagen campo "imagen")
router.post("/", upload.single("imagen"), crear);

// Editar datos generales de un producto (opcionalmente recibe imagen nueva)
router.patch("/:id", upload.single("imagen"), editarProducto);

// Actualizar solo el stock de un producto
router.patch("/:id/stock", actualizarStock);

// Cambiar solo la disponibilidad (true/false) de un producto
router.patch("/:id/disponibilidad", cambiarDisponibilidad);

export default router;