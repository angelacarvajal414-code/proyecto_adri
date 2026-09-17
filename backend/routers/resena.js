import express from "express";
import {crear, listarResenas, obtenerPorId, listarPorProducto, misResenas, actualizar, eliminar} from "../controllers/resena-controller.js";
import {verificarToken} from "../middlewares/auth.js";

const router = express.Router();

// CREAR RESEÑA

router.post(
    "/",
    verificarToken,
    crear
);

// LISTAR TODAS LAS RESEÑAS

router.get(
    "/",
    verificarToken,
    listarResenas
);


// MIS RESEÑAS

router.get(
    "/mis-resenas",
    verificarToken,
    misResenas
);

// ==========================================
// RESEÑAS DE UN PRODUCTO
// ==========================================

router.get(
    "/producto/:id_producto",
    verificarToken,
    listarPorProducto
);


// ==========================================
// OBTENER RESEÑA POR ID
// ==========================================

router.get(
    "/:id",
    verificarToken,
    obtenerPorId
);


// ==========================================
// ACTUALIZAR RESEÑA
// ==========================================

router.put(
    "/:id",
    verificarToken,
    actualizar
);


// ==========================================
// ELIMINAR RESEÑA
// ==========================================

router.delete(
    "/:id",
    verificarToken,
    eliminar
);


export default router;



// ============================================================
// RESEÑAS
// ============================================================


// POST - Crear reseña
// URL: http://localhost:3000/api/resenas/
// Body: JSON
//
// {
//     "id_producto": "ID_DEL_PRODUCTO",
//     "calificacion": 5,
//     "comentario": "Excelente producto"
// }
//
// Requiere autenticación.


// GET - Obtener todas las reseñas
// URL: http://localhost:3000/api/resenas/
// Body: No requiere.
//
// Requiere autenticación.


// GET - Obtener mis reseñas
// URL: http://localhost:3000/api/resenas/mis-resenas
// Body: No requiere.
//
// Requiere autenticación.


// GET - Obtener reseñas de un producto
// URL: http://localhost:3000/api/resenas/producto/:id_producto
// Ejemplo: http://localhost:3000/api/resenas/producto/ID_PRODUCTO
// Body: No requiere.
//
// Requiere autenticación.


// GET - Obtener reseña por ID
// URL: http://localhost:3000/api/resenas/:id
// Ejemplo: http://localhost:3000/api/resenas/1
// Body: No requiere.
//
// Requiere autenticación.


// PUT - Actualizar reseña
// URL: http://localhost:3000/api/resenas/:id
// Ejemplo: http://localhost:3000/api/resenas/1
// Body: JSON
//
// {
//     "calificacion": 4,
//     "comentario": "Muy buen producto"
// }
//
// Requiere autenticación.


// DELETE - Eliminar reseña
// URL: http://localhost:3000/api/resenas/:id
// Ejemplo: http://localhost:3000/api/resenas/1
// Body: No requiere.
//
// Requiere autenticación.

