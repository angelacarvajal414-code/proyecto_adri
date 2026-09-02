import express from "express";
import {crear, listarPedidos, obtenerPedido, misPedidos, cambiarEstado} from "../controllers/pedidos-controller.js";
import {verificarToken, verificarRol} from "../middlewares/auth.js";

const router = express.Router();

// CREAR PEDIDO

router.post(
    "/",
    verificarToken,
    crear
);

// MIS PEDIDOS

router.get(
    "/mis-pedidos",
    verificarToken,
    misPedidos
);

// LISTAR TODOS LOS PEDIDOS
// Solo administrador, mesero y cocina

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

// OBTENER PEDIDO POR ID

router.get(
    "/:id",
    verificarToken,
    obtenerPedido
);

// CAMBIAR ESTADO
// Administrador, mesero y cocina

router.patch(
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