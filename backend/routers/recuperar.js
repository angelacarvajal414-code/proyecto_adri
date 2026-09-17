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

// ============================================================
// RECUPERACIÓN DE CONTRASEÑA
// ============================================================


// POST - Solicitar código de recuperación
// URL: http://localhost:3000/api/recuperar/forgot-password
// Body: JSON
//
// {
//     "correo": "angela@gmail.com"
// }
//
// No requiere autenticación.
// Envía un código de recuperación al correo.


 // POST - Verificar código y cambiar contraseña
// URL: http://localhost:3000/api/recuperar/verify-code
// Body: JSON
//
// {
//     "correo": "angela@gmail.com",
//     "codigo": "123456",
//     "nuevaContrasena": "Nueva123"
// }
//
// No requiere autenticación.
