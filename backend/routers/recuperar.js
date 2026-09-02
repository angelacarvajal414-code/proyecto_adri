import { Router } from "express";
import { forgotPassword, verifyCode } from "../controllers/recuperar-controller.js"; // Ajusta la ruta a tu carpeta de controladores si es necesario

const router = Router();

// Endpoint para solicitar el envío del código de recuperación por correo
// URL: POST /api/recuperar/forgot-password
router.post("/forgot-password", forgotPassword);

// Endpoint para verificar el código y cambiar la contraseña
// URL: POST /api/recuperar/verify-code
router.post("/verify-code", verifyCode);

export default router;