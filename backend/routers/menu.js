import express from "express";

import {
    crear,
    listarMenus,
    obtener,
    editar,
    eliminar,
    listarDisponibles
} from "../controllers/menu-controller.js";

import {
    verificarToken,
    verificarRol
} from "../middlewares/auth.js";


const router = express.Router();


// ============================================================
// MENÚ
// ============================================================


// ============================================================
// POST - Agregar un producto al menú
// URL: http://localhost:3000/api/menu/
// No requiere autenticación para permitir consultar el menú antes de registrarse.
// Rol permitido: administrador
//
// Body:
// {
//     "producto_id": 1,
//     "categoria_id": 1,
//     "disponible": true
// }
// ============================================================

router.post(
    "/",
    verificarToken,
    verificarRol("administrador", "admin"),
    crear
);


// ============================================================
// GET - Obtener todos los elementos del menú
// URL: http://localhost:3000/api/menu/
// Autenticación: Bearer Token
//
// Body: No requiere
// ============================================================

router.get(
    "/",
    verificarToken,
    listarMenus
);


// ============================================================
// GET - Obtener menú disponible
// URL: http://localhost:3000/api/menu/disponibles
// Autenticación: Bearer Token
//
// Body: No requiere
// ============================================================

router.get(
    "/disponibles",
    listarDisponibles
);


// ============================================================
// GET - Obtener un elemento del menú por ID
// URL: http://localhost:3000/api/menu/:id
// Autenticación: Bearer Token
//
// Ejemplo:
// http://localhost:3000/api/menu/1
//
// Body: No requiere
// ============================================================

router.get(
    "/:id",
    verificarToken,
    obtener
);


// ============================================================
// PUT - Actualizar un elemento del menú
// URL: http://localhost:3000/api/menu/:id
// Autenticación: Bearer Token
// Rol permitido: administrador
//
// Ejemplo:
// http://localhost:3000/api/menu/1
//
// Body:
// {
//     "categoria_id": 2,
//     "disponible": false
// }
// ============================================================

router.put(
    "/:id",
    verificarToken,
    verificarRol("administrador", "admin"),
    editar
);


// ============================================================
// DELETE - Eliminar un elemento del menú
// URL: http://localhost:3000/api/menu/:id
// Autenticación: Bearer Token
// Rol permitido: administrador
//
// Ejemplo:
// http://localhost:3000/api/menu/1
//
// Body: No requiere
// ============================================================

router.delete(
    "/:id",
    verificarToken,
    verificarRol("administrador", "admin"),
    eliminar
);


export default router;