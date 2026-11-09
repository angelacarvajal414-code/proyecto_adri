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
// Roles: administrador, mesero, cocina, cliente
// - Staff: avance del flujo habitual
// - Cliente: solo puede enviar estado "Cancelado" si el pedido
//   está Pendiente y le pertenece
//
// Body: { "estado": "Cancelado" }  (cliente)
// Transiciones: Pendiente → Preparando → Listo → En camino → Entregado
//               Pendiente → Cancelado
// ============================================================

router.put(
    "/:id/estado",
    verificarToken,
    verificarRol(
        "administrador",
        "mesero",
        "cocina",
        "cliente"
    ),
    cambiarEstado
);


export default router;
