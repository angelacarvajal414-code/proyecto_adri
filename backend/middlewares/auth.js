import jwt from "jsonwebtoken";
import { obtenerUsuarioActivoPorId } from "../models/user-model.js";

// Verificar token
export const verificarToken = async (req, res, next) => {
    let usuario;
    try {
        // Obtener el token del header Authorization
        const authHeader = req.headers.authorization;
        if (!authHeader) {
            return res.status(401).json({
                error: "No se proporcionó el token"
            });
        }

        // Formato esperado:
        // Authorization: Bearer TOKEN
        const partes = authHeader.split(" ");

        if (
            partes.length !== 2 ||
            partes[0] !== "Bearer"
        ) {
            return res.status(401).json({
                error: "Formato de token inválido"
            });
        }

        const token = partes[1];

        // Verificar JWT
        usuario = jwt.verify(
            token,
            process.env.JWT_SECRET
        );
    } catch (error) {
        console.error("Error al verificar token:", error);

        return res.status(401).json({
            error: "Token inválido o expirado"
        });
    }

    const idUsuario = usuario.id ?? usuario.id_usuario;
    if (idUsuario === undefined || idUsuario === null) {
        return res.status(401).json({
            error: "Token inválido o expirado"
        });
    }

    try {
        const { data, error } = await obtenerUsuarioActivoPorId(idUsuario);
        if (error) {
            console.error("Error al validar el estado de la cuenta:", error);
            return res.status(500).json({
                error: "No se pudo validar la sesión"
            });
        }

        if (!data) {
            return res.status(401).json({
                error: "La cuenta ya no está disponible"
            });
        }

        req.usuario = usuario;
        next();
    } catch (error) {
        console.error("Error al validar el estado de la cuenta:", error);
        return res.status(500).json({
            error: "No se pudo validar la sesión"
        });
    }
};

// Verificar rol del usuario
export const verificarRol = (...rolesPermitidos) => {
    return (req, res, next) => {
        if (!req.usuario) {
            return res.status(401).json({
                error: "Usuario no autenticado"
            });
        }

        if (!rolesPermitidos.includes(req.usuario.rol)) {
            return res.status(403).json({
                error: "No tienes permisos para realizar esta acción"
            });
        }

        next();
    };
};

// Verificar si el usuario puede modificar el recurso
export const verificarPropietarioOAdministrador = (req, res, next) => {
    try {
        const { id } = req.params;
        const idUsuarioAutenticado =
            req.usuario.id ?? req.usuario.id_usuario;

        // El administrador puede modificar cualquier usuario
        if (req.usuario.rol === "administrador") {
            return next();
        }

        // Los demás usuarios solo pueden modificar su propia información
        if (
            idUsuarioAutenticado === undefined ||
            idUsuarioAutenticado === null ||
            String(idUsuarioAutenticado) !== String(id)
        ) {
            return res.status(403).json({
                error: "No tienes permisos para modificar este usuario"
            });
        }

        next();

    } catch (error) {
        console.error(
            "Error al verificar permisos:",
            error
        );
        return res.status(500).json({
            error: "Error interno del servidor"
        });
    }
};