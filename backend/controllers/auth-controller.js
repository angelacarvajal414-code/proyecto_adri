import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import { randomInt } from "node:crypto";

import { supabase } from "../config/supabase.js";

import {
    obtenerUsuarioPorCorreo
} from "../models/user-model.js";

import {
    enviarCodigoVerificacion
} from "../services/emailServices.js";


// ==========================================
// REGISTRO
// ==========================================

export const registro = async (
    req,
    res
) => {

    try {

        const {
            nombre,
            telefono
        } = req.body;
        const correo = typeof req.body?.correo === "string"
            ? req.body.correo.trim().toLowerCase()
            : "";


        const password =
            req.body.password ||
            req.body.contrasena;


        // ======================================
        // 1. VALIDAR CAMPOS OBLIGATORIOS
        // ======================================

        if (
            !nombre ||
            !correo ||
            !password
        ) {

            return res.status(400).json({

                error:
                    "Todos los campos obligatorios deben ser completados"

            });

        }


        // ======================================
        // 2. VERIFICAR SI EL CORREO YA EXISTE
        // ======================================

        const {
            data: usuarioExiste,
            error: errorBusqueda
        } = await obtenerUsuarioPorCorreo(
            correo
        );


        if (errorBusqueda) {

            return res.status(500).json({

                error:
                    errorBusqueda.message

            });

        }


        if (usuarioExiste) {

            return res.status(400).json({

                error:
                    "El correo ya está registrado"

            });

        }


        const hashedPassword = await bcrypt.hash(password, 10);
        const codigoVerificacion = randomInt(100000, 1000000).toString();
        const codigoVerificacionExpiracion = new Date(
            Date.now() + 15 * 60 * 1000
        ).toISOString();

        const { error: errorUsuarios } = await supabase
            .from("usuarios")
            .upsert({
                nombre,
                correo,
                telefono: telefono || null,
                contraseña: hashedPassword,
                rol: "cliente",
                codigoverificacion: codigoVerificacion,
                codigoVerificacionExpiracion
            }, {
                onConflict: "correo"
            });

        if (errorUsuarios) {
            const codigoError = errorUsuarios.code;
            console.error("Error al guardar el usuario sin verificar:", {
                code: codigoError,
                message: errorUsuarios.message
            });
            const mensajeError = codigoError === "PGRST205" || codigoError === "42P01"
                ? "Supabase no encuentra la tabla usuarios. Verifica que exista en el proyecto configurado en el backend."
                : codigoError === "42501"
                    ? "El backend no tiene permisos para guardar usuarios. Verifica la clave de servidor de Supabase."
                    : codigoError === "42703"
                        ? "La tabla usuarios no coincide con el esquema esperado. Verifica sus columnas de registro y verificación."
                        : `No se pudo guardar el usuario${codigoError ? ` (código ${codigoError})` : ""}.`;
            return res.status(500).json({
                error: mensajeError
            });
        }

        const resultadoEnvio = await enviarCodigoVerificacion(
            correo,
            nombre,
            codigoVerificacion
        );

        return res.status(201).json({
            mensaje: resultadoEnvio.exito
                ? "Te enviamos un código de verificación. Tu cuenta quedará activada cuando lo ingreses."
                : "No se pudo enviar el código. Tu cuenta aún no está verificada; usa “Reenviar código” para solicitar otro.",
            emailEnviado: resultadoEnvio.exito
        });


    } catch (error) {

        console.error(
            "Error en el registro:",
            error
        );


        return res.status(500).json({

            error:
                error.message ||
                "Error interno del servidor"

        });

    }

};


// ==========================================
// LOGIN
// ==========================================

export const login = async (
    req,
    res
) => {

    try {

        const {
            correo
        } = req.body;


        const password =
            req.body.password ||
            req.body.contrasena;


        // ======================================
        // VALIDAR CAMPOS
        // ======================================

        if (
            !correo ||
            !password
        ) {

            return res.status(400).json({

                error:
                    "El correo y la contraseña son requeridos"

            });

        }


        // ======================================
        // BUSCAR USUARIO
        // ======================================

        const {
            data: usuario,
            error
        } = await obtenerUsuarioPorCorreo(
            correo
        );


        if (error) {

            return res.status(500).json({

                error:
                    error.message

            });

        }


        if (!usuario) {

            return res.status(401).json({

                error:
                    "Credenciales incorrectas"

            });

        }


        // ======================================
        // COMPARAR CONTRASEÑA
        // ======================================

        const passwordValida =
            await bcrypt.compare(

                password,

                usuario.contraseña

            );


        if (!passwordValida) {

            return res.status(401).json({

                error:
                    "Credenciales incorrectas"

            });

        }


        // ======================================
        // VERIFICAR CUENTA
        // ======================================

        if (!usuario.isverified) {

            return res.status(403).json({

                error:
                    "Tu cuenta no ha sido verificada. Por favor ingresa el código enviado a tu correo antes de iniciar sesión."

            });

        }


        // ======================================
        // GENERAR JWT
        // ======================================

        const token =
            jwt.sign(

                {

                    id:
                        usuario.id,

                    nombre:
                        usuario.nombre,

                    correo:
                        usuario.correo,

                    rol:
                        usuario.rol

                },

                process.env.JWT_SECRET,

                {

                    expiresIn:
                        "1h"

                }

            );


        // ======================================
        // RESPUESTA
        // ======================================

        return res.status(200).json({

            mensaje:
                "Inicio de sesión exitoso",

            token,

            usuario: {

                id:
                    usuario.id,

                nombre:
                    usuario.nombre,

                correo:
                    usuario.correo,

                telefono:
                    usuario.telefono ?? "",

                rol:
                    usuario.rol

            }

        });


    } catch (error) {

        console.error(
            "Error en el login:",
            error
        );


        return res.status(500).json({

            error:
                error.message ||
                "Error interno del servidor"

        });

    }

};


// ==========================================
// VERIFICAR CUENTA CON CÓDIGO
// ==========================================

export const verificarCuenta = async (
    req,
    res
) => {

    try {

        const {
            correo,
            codigo
        } = req.body;


        // ======================================
        // VALIDAR CAMPOS
        // ======================================

        if (
            !correo ||
            !codigo
        ) {

            return res.status(400).json({

                error:
                    "El correo y el código de verificación son requeridos"

            });

        }


        const correoNormalizado = correo.trim().toLowerCase();
        const codigoNormalizado = String(codigo).trim();
        const {
            data: usuario,
            error: errorUsuario
        } = await supabase
            .from("usuarios")
            .select('id, nombre, correo, telefono, rol, "isverified", "codigoverificacion", "codigoVerificacionExpiracion"')
            .eq("correo", correoNormalizado)
            .maybeSingle();

        if (errorUsuario) {
            console.error("Error al buscar usuario para verificar:", errorUsuario);
            return res.status(500).json({
                error: "No se pudo completar la verificación de la cuenta"
            });
        }

        if (!usuario) {
            return res.status(404).json({
                error: "No existe una cuenta pendiente de verificación para ese correo"
            });
        }

        if (usuario.isverified) {
            return res.status(400).json({
                error: "La cuenta ya se encuentra verificada"
            });
        }

        if (String(usuario.codigoverificacion).trim() !== codigoNormalizado) {
            return res.status(400).json({
                error: "El código de verificación es incorrecto"
            });
        }

        const expiracionCodigo = new Date(usuario.codigoVerificacionExpiracion);
        if (
            !usuario.codigoVerificacionExpiracion ||
            Number.isNaN(expiracionCodigo.getTime()) ||
            new Date() > expiracionCodigo
        ) {
            return res.status(400).json({
                error: "El código ha expirado. Por favor solicita uno nuevo"
            });
        }

        if (!process.env.JWT_SECRET) {
            console.error("Falta JWT_SECRET al verificar la cuenta.");
            return res.status(500).json({
                error: "JWT no configurado en el servidor"
            });
        }

        const token = jwt.sign(
            {
                id: usuario.id,
                nombre: usuario.nombre,
                correo: usuario.correo,
                rol: usuario.rol
            },
            process.env.JWT_SECRET,
            { expiresIn: "1h" }
        );

        const { error: errorUpdate } = await supabase
            .from("usuarios")
            .update({
                isverified: true,
                codigoverificacion: null,
                codigoVerificacionExpiracion: null
            })
            .eq("id", usuario.id);

        if (errorUpdate) {
            console.error("Error al verificar la cuenta existente:", errorUpdate);
            return res.status(500).json({
                error: "Error al actualizar el estado de verificación"
            });
        }


        // ======================================
        // RESPUESTA EXITOSA
        // ======================================

        return res.status(200).json({
            mensaje: "Cuenta verificada exitosamente.",
            token,
            usuario: {
                id: usuario.id,
                nombre: usuario.nombre,
                correo: usuario.correo,
                telefono: usuario.telefono ?? "",
                rol: usuario.rol
            }
        });


    } catch (error) {

        console.error(
            "Error en verificarCuenta:",
            error
        );


        return res.status(500).json({

            error:
                error.message ||
                "Error interno del servidor"

        });

    }
};

export const reenviarCodigoVerificacion = async (
    req,
    res
) => {
    try {
        const correo = typeof req.body?.correo === "string"
            ? req.body.correo.trim()
            : "";
        const correoNormalizado = correo.toLowerCase();

        if (!correoNormalizado) {
            return res.status(400).json({
                error: "El correo es requerido"
            });
        }

        const {
            data: usuario,
            error: errorUsuario
        } = await supabase
            .from("usuarios")
            .select('id, nombre, correo, "isverified"')
            .eq("correo", correoNormalizado)
            .maybeSingle();

        if (errorUsuario) {
            console.error("Error al buscar usuario para reenviar código:", errorUsuario);
            return res.status(500).json({
                error: "No se pudo consultar la cuenta"
            });
        }

        if (usuario?.isverified) {
            return res.status(400).json({
                error: "La cuenta ya se encuentra verificada"
            });
        }

        if (!usuario) {
            return res.status(404).json({
                error: "No existe una cuenta pendiente de verificación para ese correo"
            });
        }

        const nombreDestino = usuario.nombre;
        const codigoVerificacion =
            randomInt(100000, 1000000).toString();
        const codigoVerificacionExpiracion =
            new Date(Date.now() + 15 * 60 * 1000).toISOString();

        const { error: errorUpdate } = await supabase
            .from("usuarios")
            .update({
                codigoverificacion: codigoVerificacion,
                codigoVerificacionExpiracion
            })
            .eq("id", usuario.id);

        if (errorUpdate) {
            console.error("Error al actualizar el código de verificación:", errorUpdate);
            return res.status(500).json({
                error: "No se pudo generar un nuevo código de verificación"
            });
        }

        const resultadoEnvio = await enviarCodigoVerificacion(
            correoNormalizado,
            nombreDestino,
            codigoVerificacion
        );

        if (!resultadoEnvio.exito) {
            return res.status(502).json({
                error: "No se pudo enviar el código. Revisa la dirección e inténtalo de nuevo.",
                emailEnviado: false
            });
        }

        return res.status(200).json({
            mensaje: "Enviamos un nuevo código de verificación a tu correo.",
            emailEnviado: true
        });
    } catch (error) {
        console.error("Error en reenviarCodigoVerificacion:", error);
        return res.status(500).json({
            error: "Error interno al reenviar el código de verificación"
        });
    }
};