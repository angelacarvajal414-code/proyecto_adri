import express from "express";
import {registro, login} from "../controllers/auth-controller.js";
import {verificarToken} from "../middlewares/auth.js";


const router = express.Router();


// Rutas de autenticación

router.post("/register", registro);

router.post("/login", login);

router.get("/perfil", verificarToken, (req, res) => {

    return res.status(200).json({
        mensaje: "Token válido",
        usuario: req.usuario
    });
});

export default router;