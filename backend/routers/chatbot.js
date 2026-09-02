import express from "express";
import {crear, misConversaciones, obtener, activas, finalizar, enviarMensaje} from "../controllers/chatbot-controller.js";
import {verificarToken} from "../middlewares/auth.js";


const router = express.Router();


// ==========================================
// CREAR CONVERSACIÓN
// ==========================================

router.post(
    "/",
    verificarToken,
    crear
);


// ==========================================
// MIS CONVERSACIONES
// ==========================================

router.get(
    "/mis-conversaciones",
    verificarToken,
    misConversaciones
);


// ==========================================
// CONVERSACIONES ACTIVAS
// ==========================================

router.get(
    "/activas",
    verificarToken,
    activas
);


// ==========================================
// OBTENER CONVERSACIÓN
// ==========================================

router.get(
    "/:id",
    verificarToken,
    obtener
);


// ==========================================
// ENVIAR MENSAJE
// ==========================================

router.post(
    "/:id/mensajes",
    verificarToken,
    enviarMensaje
);


// ==========================================
// FINALIZAR CONVERSACIÓN
// ==========================================

router.put(
    "/:id/finalizar",
    verificarToken,
    finalizar
);


export default router;