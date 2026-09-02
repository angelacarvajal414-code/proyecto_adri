import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";

import {crearUsuario, obtenerUsuarioPorCorreo} from "../models/user-model.js";

// REGISTRO
export const registro = async (req, res) => {
    try {
        const {
            nombre,
            correo,
            telefono
        } = req.body;
        const password =
            req.body.password || req.body.contrasena;

        // Validar campos obligatorios
        if (!nombre || !correo || !password) {

            return res.status(400).json({
                error: "Faltan datos obligatorios"
            });

        }


        // Verificar si el correo ya existe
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


        // Encriptar contraseña
        const hashedPassword =
            await bcrypt.hash(password, 10);


        // Rol asignado automáticamente
        const rolPorDefecto = "cliente";


        // Crear usuario
        const { data, error } = await crearUsuario({

            nombre,
            correo,
            telefono: telefono || null,
            password: hashedPassword,
            rol: rolPorDefecto

        });


        if (error) {

            return res.status(400).json({
                error: error.message
            });

        }


        return res.status(201).json({

            mensaje: "Usuario creado exitosamente",

            usuario: {
                id_usuario: data[0].id_usuario,
                nombre: data[0].nombre,
                correo: data[0].correo,
                telefono: data[0].telefono,
                rol: data[0].rol
            }

        });

    } catch (error) {

        console.error("Error en el registro:", error);

        return res.status(500).json({
            error: error.message || "Error interno del servidor"
        });

    }
};


// LOGIN
export const login = async (req, res) => {

    try {

        const { correo } = req.body;

        const password =
            req.body.password || req.body.contrasena;


        // Validar campos
        if (!correo || !password) {

            return res.status(400).json({
                error: "Correo y contraseña son obligatorios"
            });

        }


        // Buscar usuario
        const { data: usuario, error } =
            await obtenerUsuarioPorCorreo(correo);


        if (error) {

            return res.status(500).json({
                error: error.message
            });

        }


        if (!usuario) {

            return res.status(404).json({
                error: "El usuario no existe"
            });

        }


        // Verificar estado
        if (!usuario.estado) {

            return res.status(403).json({
                error: "El usuario se encuentra inactivo"
            });

        }


        // Comparar contraseña
        const passwordValida =
            await bcrypt.compare(
                password,
                usuario.password
            );


        if (!passwordValida) {

            return res.status(400).json({
                error: "Contraseña incorrecta"
            });

        }


        // Generar JWT
        const token = jwt.sign(

            {
                id_usuario: usuario.id_usuario,
                nombre: usuario.nombre,
                correo: usuario.correo,
                rol: usuario.rol
            },

            process.env.JWT_SECRET,

            {
                expiresIn: "1h"
            }

        );


        return res.status(200).json({

            mensaje: "Inicio de sesión exitoso",

            token,

            usuario: {

                id_usuario: usuario.id_usuario,
                nombre: usuario.nombre,
                correo: usuario.correo,
                rol: usuario.rol

            }

        });

    } catch (error) {

        console.error("Error en el login:", error);

        return res.status(500).json({
            error: error.message || "Error interno del servidor"
        });

    }
};