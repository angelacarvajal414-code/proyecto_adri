import express from "express";
import {
    listarUsuarios,
    crearUsuarioAdministrativo,
    obtenerUsuario,
    editarUsuario,
    eliminar
} from "../controllers/usuarios-controller.js";
import {verificarToken, verificarRol, verificarPropietarioOAdministrador} from "../middlewares/auth.js";

const router = express.Router();

// CREAR USUARIO
// Solo administrador
router.post(
    "/",
    verificarToken,
    verificarRol("administrador"),
    crearUsuarioAdministrativo
);

// LISTAR TODOS LOS USUARIOS
// Solo administrador
router.get(
    "/",
    verificarToken,
    verificarRol("administrador"),
    listarUsuarios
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

// ANONIMIZAR CUENTA
// El usuario puede anonimizar su propia cuenta; el administrador puede
// anonimizar cualquier cuenta sin eliminar el historial de pedidos.
router.delete(
    "/:id",
    verificarToken,
    verificarPropietarioOAdministrador,
    eliminar
);

export default router;



// ============================================================
// GESTIÓN DE USUARIOS
// ============================================================


// GET - Obtener todos los usuarios
// URL: http://localhost:3000/api/usuarios/
// Body: No requiere.
//
// Requiere autenticación.
// Solo administrador.



// GET - Obtener usuario por ID
// URL: http://localhost:3000/api/usuarios/:id
// Ejemplo: http://localhost:3000/api/usuarios/1
// Body: No requiere.
//
// Requiere autenticación.
// Solo administrador.


// PUT - Actualizar usuario
// URL: http://localhost:3000/api/usuarios/:id
// Ejemplo: http://localhost:3000/api/usuarios/1
// Body: JSON
//
// {
//     "nombre": "Angela",
//     "correo": "angela@gmail.com",
//     "telefono": "3001234567",
//     "password": "12345678",
//     "turno": "mañana"
// }
//
// Requiere autenticación.
// El usuario puede actualizar sus propios datos.
// El administrador puede actualizar los datos de cualquier usuario.


// DELETE - Anonimizar cuenta sin borrar el historial de pedidos
// URL: http://localhost:3000/api/usuarios/:id
// Ejemplo: http://localhost:3000/api/usuarios/1
// Body: No requiere.
//
// Requiere autenticación.
// El usuario puede eliminar su propia cuenta; el administrador puede eliminar
// cualquier cuenta.