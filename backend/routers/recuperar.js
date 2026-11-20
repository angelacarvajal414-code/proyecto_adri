import { Router } from "express";
import {
    forgotPassword,
    validateCode,
    verifyCode
} from "../controllers/recuperar-controller.js";

const router = Router();

// POST /api/recuperar/forgot-password  { correo }
router.post("/forgot-password", forgotPassword);

// POST /api/recuperar/validate-code  { correo, codigo }  — no consume el código
router.post("/validate-code", validateCode);

// POST /api/recuperar/verify-code  { correo, codigo, nuevaContrasena }
router.post("/verify-code", verifyCode);

export default router;
