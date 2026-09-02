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