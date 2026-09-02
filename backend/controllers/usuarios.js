import bcrypt from "bcrypt";
import {obtenerUsuarios, obtenerUsuarioPorId, actualizarUsuario, desactivarUsuario} from "../models/user-model.js";

// OBTENER TODOS LOS USUARIOS

export const listarUsuarios = async (req, res) => {
    try {
        const { data, error } = await obtenerUsuarios();

        if (error) {
            return res.status(500).json({
                error: error.message
            });
        }

        // Nunca devolver contraseñas
        const usuarios = data.map((usuario) => {
            const {
                password,
                ...usuarioSinPassword
            } = usuario;
            return usuarioSinPassword;
        });

        return res.status(200).json({
            usuarios
        });

    } catch (error) {
        console.error("Error al obtener usuarios:", error);
        return res.status(500).json({
            error: "Error interno del servidor"
        });
    }
};

// OBTENER USUARIO POR ID
export const obtenerUsuario = async (req, res) => {
    try {
        const { id } = req.params;

        const { data, error } =
            await obtenerUsuarioPorId(id);

        if (error) {
            return res.status(500).json({
                error: error.message
            });
        }

        if (!data) {
            return res.status(404).json({
                error: "Usuario no encontrado"
            });
        }

        const {
            password,
            ...usuarioSinPassword
        } = data;

        return res.status(200).json({
            usuario: usuarioSinPassword
        });

    } catch (error) {
        console.error("Error al obtener usuario:", error);
        return res.status(500).json({
            error: "Error interno del servidor"
        });
    }
};

// ==========================================
// OBTENER PERFIL DEL USUARIO AUTENTICADO
// ==========================================

export const obtenerPerfil = async (req, res) => {
    try {
        const id_usuario = req.usuario.id_usuario;
        const { data, error } =
            await obtenerUsuarioPorId(id_usuario);
        if (error) {
            return res.status(500).json({
                error: error.message
            });
        }
        if (!data) {
            return res.status(404).json({
                error: "Usuario no encontrado"
            });
        }

        // No enviar la contraseña
        const {
            password,
            ...usuarioSinPassword
        } = data;

        return res.status(200).json({
            usuario: usuarioSinPassword
        });

    } catch (error) {
        console.error(
            "Error al obtener perfil:",
            error
        );
        return res.status(500).json({
            error: "Error interno del servidor"
        });
    }
};

// ACTUALIZAR USUARIO
export const editarUsuario = async (req, res) => {
    try {
        const { id } = req.params;
        const {
            nombre,
            correo,
            telefono,
            password,
            turno
        } = req.body;

        const camposActualizar = {};

        if (nombre !== undefined) {
            camposActualizar.nombre = nombre;
        }

        if (correo !== undefined) {
            camposActualizar.correo = correo;
        }

        if (telefono !== undefined) {
            camposActualizar.telefono = telefono;
        }

        // El turno solamente puede ser modificado
        // por un administrador
        if (
        turno !== undefined &&
        req.usuario.rol === "administrador"
        ) {
        camposActualizar.turno = turno;
        }

        // Si se envía una nueva contraseña,
        // también se encripta
        if (password !== undefined) {
            camposActualizar.password =
                await bcrypt.hash(password, 10);
        }

        if (Object.keys(camposActualizar).length === 0) {
            return res.status(400).json({
                error: "No se enviaron campos para actualizar"
            });
        }

        const { data, error } =
            await actualizarUsuario(
                id,
                camposActualizar
            );

        if (error) {
            return res.status(400).json({
                error: error.message
            });
        }

        if (!data) {
            return res.status(404).json({
                error: "Usuario no encontrado"
            });

        }


        const {
            password: passwordOculta,
            ...usuarioSinPassword
        } = data;


        return res.status(200).json({

            mensaje: "Usuario actualizado correctamente",

            usuario: usuarioSinPassword

        });


    } catch (error) {

        console.error("Error al actualizar usuario:", error);

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};


// ==========================================
// DESACTIVAR USUARIO
// ==========================================

export const desactivar = async (req, res) => {

    try {

        const { id } = req.params;


        const { data, error } =
            await desactivarUsuario(id);


        if (error) {

            return res.status(400).json({
                error: error.message
            });

        }


        if (!data) {

            return res.status(404).json({
                error: "Usuario no encontrado"
            });

        }


        const {
            password,
            ...usuarioSinPassword
        } = data;


        return res.status(200).json({

            mensaje: "Usuario desactivado correctamente",

            usuario: usuarioSinPassword

        });


    } catch (error) {

        console.error("Error al desactivar usuario:", error);

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};