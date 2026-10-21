import express from "express";

import {
    crear,
    listarPedidos,
    obtenerPedido,
    misPedidos,
    cambiarEstado
} from "../controllers/pedidos-controller.js";

import {
    verificarToken,
    verificarRol
} from "../middlewares/auth.js";


const router = express.Router();


// ============================================================
// PEDIDOS
// ============================================================


// ============================================================
// POST - Crear un pedido
// URL: http://localhost:3000/api/pedidos/
// Autenticación: Bearer Token
//
// Body:
// {
//     "mesa_id": 1, // Obligatorio: ID numérico real de una mesa disponible.
//     "productos": [
//         {
//             "menu_id": 1,
//             "cantidad": 2,
//             "adicionales": [
//                 {
//                     "adicional_id": 1,
//                     "cantidad": 1
//                 }
//             ]
//         }
//     ]
// }
// ============================================================

router.post(
    "/",
    verificarToken,
    crear
);


// ============================================================
// GET - Obtener los pedidos del usuario autenticado
// URL: http://localhost:3000/api/pedidos/mis-pedidos
// Autenticación: Bearer Token
//
// Body: No requiere
// ============================================================

router.get(
    "/mis-pedidos",
    verificarToken,
    misPedidos
);


// ============================================================
// GET - Obtener todos los pedidos
// URL: http://localhost:3000/api/pedidos/
// Autenticación: Bearer Token
// Roles permitidos: administrador, mesero, cocina
//
// Body: No requiere
// ============================================================

router.get(
    "/",
    verificarToken,
    verificarRol(
        "administrador",
        "mesero",
        "cocina"
    ),
    listarPedidos
);


// ============================================================
// GET - Obtener un pedido por ID
// URL: http://localhost:3000/api/pedidos/:id
// Autenticación: Bearer Token
//
// Ejemplo:
// http://localhost:3000/api/pedidos/1
//
// Body: No requiere
// ============================================================

router.get(
    "/:id",
    verificarToken,
    obtenerPedido
);


// ============================================================
// PUT - Actualizar estado de un pedido
// URL: http://localhost:3000/api/pedidos/:id/estado
// Autenticación: Bearer Token
// Roles permitidos: administrador, mesero, cocina
//
// Ejemplo:
// http://localhost:3000/api/pedidos/1/estado
//
// Body:
// {
//     "estado": "En camino"
// }
//
// Transiciones permitidas (una por solicitud):
// - Pendiente → Preparando → Listo → En camino → Entregado
// ============================================================

router.put(
    "/:id/estado",
    verificarToken,
    verificarRol(
        "administrador",
        "mesero",
        "cocina"
    ),
    cambiarEstado
);


export default router;