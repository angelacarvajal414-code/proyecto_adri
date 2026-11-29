import bcrypt from "bcrypt";
import {
    obtenerUsuarios,
    obtenerUsuarioPorId,
    obtenerUsuarioPorCorreo,
    crearUsuario,
    actualizarUsuario,
    eliminarUsuario
} from "../models/user-model.js";

const esCorreoValido = (correo) =>
    typeof correo === "string" &&
    /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(correo.trim());

const sinContrasena = (usuario) => {
    const {
        password,
        contraseña,
        ...usuarioSeguro
    } = usuario;
    return usuarioSeguro;
};

const rolesAsignables = ["cliente", "mesero", "cocina", "administrador"];

const normalizarRol = (rol) => {
    let r = String(rol ?? "").toLowerCase().trim();
    if (r === "admin") r = "administrador";
    if (r === "cocinero") r = "cocina";
    return r;
};

const esAdmin = (rol) => {
    const r = normalizarRol(rol);
    return r === "administrador";
};

// CREAR USUARIO DESDE ADMINISTRACIÓN
export const crearUsuarioAdministrativo = async (req, res) => {
    try {
        const nombre = typeof req.body?.nombre === "string"
            ? req.body.nombre.trim()
            : "";
        const correo = typeof req.body?.correo === "string"
            ? req.body.correo.trim().toLowerCase()
            : "";
        const telefono = typeof req.body?.telefono === "string"
            ? req.body.telefono.trim()
            : null;
        const password = req.body?.password;
        const rol = normalizarRol(req.body?.rol);

        if (!nombre || !correo || !password) {
            return res.status(400).json({
                error: "Nombre, correo y contraseña son obligatorios"
            });
        }
        if (!esCorreoValido(correo)) {
            return res.status(400).json({
                error: "Ingresa un correo electrónico válido"
            });
        }
        if (typeof password !== "string" || password.length < 6) {
            return res.status(400).json({
                error: "La contraseña debe tener mínimo 6 caracteres"
            });
        }
        if (!rolesAsignables.includes(rol)) {
            return res.status(400).json({
                error: "Rol inválido"
            });
        }

        const { data: usuarioExiste, error: errorBusqueda } =
            await obtenerUsuarioPorCorreo(correo);

        if (errorBusqueda) {
            return res.status(500).json({
                error: errorBusqueda.message
            });
        }
        if (usuarioExiste) {
            return res.status(400).json({
                error: "El correo ya está registrado"
            });
        }

        const contraseña = await bcrypt.hash(password, 10);
        const { data, error } = await crearUsuario(
            nombre,
            correo,
            telefono,
            contraseña,
            rol,
            null,
            null,
            true
        );

        if (error) {
            return res.status(400).json({
                error: error.message
            });
        }

        return res.status(201).json({
            mensaje: "Usuario creado correctamente",
            usuario: sinContrasena(data)
        });
    } catch (error) {
        console.error("Error al crear usuario desde administración:", error);
        return res.status(500).json({
            error: "Error interno del servidor"
        });
    }
};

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
        const usuarios = data.map(sinContrasena);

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

        return res.status(200).json({
            usuario: sinContrasena(data)
        });

    } catch (error) {
        console.error("Error al obtener usuario:", error);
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
            turno,
            rol
        } = req.body;

        const camposActualizar = {};

        if (nombre !== undefined) {
            camposActualizar.nombre = nombre;
        }

        if (correo !== undefined) {
            if (!esCorreoValido(correo)) {
                return res.status(400).json({
                    error: "Ingresa un correo electrónico válido"
                });
            }
            camposActualizar.correo = correo.trim().toLowerCase();
        }

        if (telefono !== undefined && telefono !== null) {
            if (typeof telefono !== "string") {
                return res.status(400).json({
                    error: "El teléfono debe ser una cadena de texto"
                });
            }
            camposActualizar.telefono = telefono.trim();
        }

        // El turno solamente puede ser modificado
        // por un administrador
        if (
            turno !== undefined &&
            esAdmin(req.usuario?.rol)
        ) {
            camposActualizar.turno = turno;
        }

        // Rol: solo un administrador puede cambiarlo.
        // Valores permitidos: cliente, mesero, cocina y administrador.
        if (rol !== undefined) {
            if (!esAdmin(req.usuario?.rol)) {
                return res.status(403).json({
                    error: "Solo un administrador puede cambiar el rol"
                });
            }
            const r = normalizarRol(rol);
            if (!rolesAsignables.includes(r)) {
                return res.status(400).json({
                    error: "Rol inválido"
                });
            }
            camposActualizar.rol = r;
        }

        // Si se envía una nueva contraseña,
        // también se encripta
        if (password !== undefined) {
            if (typeof password !== "string" || password.length < 6) {
                return res.status(400).json({
                    error: "La contraseña debe tener mínimo 6 caracteres"
                });
            }
            camposActualizar.contraseña = await bcrypt.hash(password, 10);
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


        return res.status(200).json({

            mensaje: "Usuario actualizado correctamente",

            usuario: sinContrasena(data)

        });


    } catch (error) {

        console.error("Error al actualizar usuario:", error);

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};


// ==========================================
// ELIMINAR USUARIO
// ==========================================

export const eliminar = async (req, res) => {

    try {

        const { id } = req.params;


        const { data, error } =
            await eliminarUsuario(id);

        if (error) {
            console.error("Error al anonimizar usuario:", error);
            return res.status(500).json({
                error: "No se pudo eliminar la cuenta. Inténtalo más tarde."
            });
        }

        if (!data) {
            return res.status(404).json({
                error: "Usuario no encontrado"
            });
        }

        return res.status(200).json({
            mensaje: "Cuenta eliminada correctamente"
        });


    } catch (error) {

        console.error("Error al eliminar usuario:", error);

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};
