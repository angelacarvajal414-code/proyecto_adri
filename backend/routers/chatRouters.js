import express from "express";
import {
    chatearConAdri,
    obtenerHistorialAdri
} from "../controllers/chatbot-controller.js";

const router = express.Router();

router.post("/", chatearConAdri);
router.get("/historial/:sesionId", obtenerHistorialAdri);

export default router;

// ============================================================
// CHAT CON MIMOS
// ============================================================


// POST - Enviar mensaje a chatbot
// URL: http://localhost:3000/api/chat/
// Body: JSON
//
// {
//     "message": "Hola, ¿qué productos tienen disponibles?"
// }
//
// También acepta el campo "mensaje".
// No requiere autenticación actualmente.


// GET - Obtener historial de conversación
// URL: http://localhost:3000/api/chat/historial/:sesionId
// Ejemplo: http://localhost:3000/api/chat/historial/123
// Body: No requiere.
//
// No requiere autenticación actualmente.
