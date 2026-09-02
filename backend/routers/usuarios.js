import express from "express";
import {listarUsuarios, obtenerUsuario, obtenerPerfil, editarUsuario, desactivar} from "../controllers/usuarios-controller.js";
import {verificarToken, verificarRol, verificarPropietarioOAdministrador} from "../middlewares/auth.js";

const router = express.Router();

// LISTAR TODOS LOS USUARIOS
// Solo administrador
router.get(
    "/",
    verificarToken,
    verificarRol("administrador"),
    listarUsuarios
);


router.get(
    "/perfil",
    verificarToken,
    obtenerPerfil
);

// OBTENER USUARIO POR ID
// Solo administrador
router.get(
    "/:id",
    verificarToken,
    verificarRol("administrador"),
    obtenerUsuario
);

// ACTUALIZAR USUARIO
router.put(
    "/:id",
    verificarToken,
    verificarPropietarioOAdministrador,
    editarUsuario
);

// DESACTIVAR USUARIO
// Solo administrador
router.patch(
    "/:id/desactivar",
    verificarToken,
    verificarRol("administrador"),
    desactivar
);

export default router;