import express from "express";

import {
    crear,
    listarCategorias,
    obtener,
    editar,
    eliminar
} from "../controllers/categoria-controller.js";

import {
    verificarToken,
    verificarRol
} from "../middlewares/auth.js";


const router = express.Router();


// ============================================================
// CATEGORÍAS
// ============================================================


// ============================================================
// POST - Crear una categoría
// URL: http://localhost:3000/api/categorias/
// Autenticación: Bearer Token
// Rol permitido: administrador
//
// Body:
// {
//     "nombre": "Platos fuertes"
// }
// ============================================================

router.post(
    "/",
    verificarToken,
    verificarRol("administrador"),
    crear
);


// ============================================================
// GET - Obtener todas las categorías
// URL: http://localhost:3000/api/categorias/
// Autenticación: Bearer Token
//
// Body: No requiere
// ============================================================

router.get(
    "/",
    verificarToken,
    listarCategorias
);


// ============================================================
// GET - Obtener una categoría por ID
// URL: http://localhost:3000/api/categorias/:id
// Autenticación: Bearer Token
//
// Ejemplo:
// http://localhost:3000/api/categorias/1
//
// Body: No requiere
// ============================================================

router.get(
    "/:id",
    verificarToken,
    obtener
);


// ============================================================
// PUT - Actualizar una categoría
// URL: http://localhost:3000/api/categorias/:id
// Autenticación: Bearer Token
// Rol permitido: administrador
//
// Ejemplo:
// http://localhost:3000/api/categorias/1
//
// Body:
// {
//     "nombre": "Bebidas"
// }
// ============================================================

router.put(
    "/:id",
    verificarToken,
    verificarRol("administrador"),
    editar
);


// ============================================================
// DELETE - Eliminar una categoría
// URL: http://localhost:3000/api/categorias/:id
// Autenticación: Bearer Token
// Rol permitido: administrador
//
// Ejemplo:
// http://localhost:3000/api/categorias/1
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