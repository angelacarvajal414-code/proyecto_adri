import express from "express";
import { upload } from "../config/cloudinary.js";

import {
    crear,
    listarAdicionales,
    obtener,
    editar,
    eliminar
} from "../controllers/adicional-controller.js";

import {
    verificarToken,
    verificarRol
} from "../middlewares/auth.js";


const router = express.Router();


// ============================================================
// ADICIONALES
// ============================================================


// ============================================================
// POST - Crear un adicional
// URL: http://localhost:3000/api/adicionales/
// Autenticación: Bearer Token
// Rol permitido: administrador
//
// Body:
// {
//     "nombre": "Chicharrón extra",
//     "precio": 5000
// }
// ============================================================

router.post(
    "/",
    verificarToken,
    verificarRol("administrador"),
    upload.single("imagen"),
    crear
);


// ============================================================
// GET - Obtener todos los adicionales
// URL: http://localhost:3000/api/adicionales/
// Autenticación: Bearer Token
//
// Body: No requiere
// ============================================================

router.get(
    "/",
    verificarToken,
    listarAdicionales
);


// ============================================================
// GET - Obtener un adicional por ID
// URL: http://localhost:3000/api/adicionales/:id
// Autenticación: Bearer Token
//
// Ejemplo:
// http://localhost:3000/api/adicionales/1
//
// Body: No requiere
// ============================================================

router.get(
    "/:id",
    verificarToken,
    obtener
);


// ============================================================
// PUT - Actualizar un adicional
// URL: http://localhost:3000/api/adicionales/:id
// Autenticación: Bearer Token
// Rol permitido: administrador
//
// Ejemplo:
// http://localhost:3000/api/adicionales/1
//
// Body:
// {
//     "nombre": "Chicharrón extra",
//     "precio": 6000
// }
// ============================================================

router.put(
    "/:id",
    verificarToken,
    verificarRol("administrador"),
    upload.single("imagen"),
    editar
);


// ============================================================
// DELETE - Eliminar un adicional
// URL: http://localhost:3000/api/adicionales/:id
// Autenticación: Bearer Token
// Rol permitido: administrador
//
// Ejemplo:
// http://localhost:3000/api/adicionales/1
//
// Body: No requiere
// ============================================================

router.delete(
    "/:id",
    verificarToken,
    verificarRol("administrador"),
    eliminar
);


export default router;