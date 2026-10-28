import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import { randomInt } from "node:crypto";

import { supabase } from "../config/supabase.js";

import {
    crearUsuario,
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


        // ======================================
        // 3. ENCRIPTAR CONTRASEÑA
        // ======================================

        const hashedPassword =
            await bcrypt.hash(
                password,
                10
            );


        // ======================================
        // 4. ROL POR DEFECTO
        // ======================================

        const rolPorDefecto =
            "cliente";


        // ======================================
        // 5. GENERAR CÓDIGO DE 6 DÍGITOS
        // ======================================

        const codigoVerificacion =
            randomInt(100000, 1000000).toString();


        const codigoVerificacionExpiracion =
            new Date(
                Date.now() +
                15 * 60 * 1000
            ).toISOString();


        // ======================================
        // 6. CREAR USUARIO
        // ======================================

        const {
            data,
            error
        } = await crearUsuario(

            nombre,

            correo,

            telefono || null,

            hashedPassword,

            rolPorDefecto,

            codigoVerificacion,

            codigoVerificacionExpiracion

        );


        if (error) {

            console.error(
                "Error al crear usuario:",
                error
            );


            return res.status(500).json({

                error:
                    "Error al crear el usuario en la base de datos"

            });

        }


        // ======================================
        // 7. ENVIAR CÓDIGO CON BREVO
        // ======================================

        const resultadoEnvio =
            await enviarCodigoVerificacion(

                correo,

                nombre,

                codigoVerificacion

            );


        // ======================================
        // 8. RESPUESTA DEL USUARIO
        // ======================================

        const usuarioRespuesta = {

            id:
                data.id,

            nombre:
                data.nombre,

            correo:
                data.correo,

            rol:
                data.rol

        };


        // ======================================
        // 9. SI BREVO FALLA
        // ======================================

        if (!resultadoEnvio.exito) {

            return res.status(201).json({

                mensaje:
                    "Tu cuenta fue creada, pero no pudimos enviar el código. Usa “Reenviar código” para solicitar otro.",

                emailEnviado:
                    false,

                usuario:
                    usuarioRespuesta

            });

        }


        // ======================================
        // REGISTRO EXITOSO
        // ======================================

        return res.status(201).json({

            mensaje:
                "Usuario registrado exitosamente. Hemos enviado un código de 6 dígitos a tu correo.",

            emailEnviado:
                true,

            usuario:
                usuarioRespuesta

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


        // ======================================
        // 1. BUSCAR USUARIO
        // ======================================

        const {
            data: usuario,
            error: errorUsuario
        } = await supabase

            .from("usuarios")

            .select(`

                id,
                correo,
                "isverified",
                "codigoverificacion",
                "codigoVerificacionExpiracion"

            `)

            .eq(
                "correo",
                correo
            )

            .single();


        if (
            errorUsuario ||
            !usuario
        ) {

            return res.status(404).json({

                error:
                    "Usuario no encontrado"

            });

        }


        // ======================================
        // 2. REVISAR SI YA ESTÁ VERIFICADO
        // ======================================

        if (usuario.isverified) {

            return res.status(400).json({

                error:
                    "La cuenta ya se encuentra verificada"

            });

        }


        // ======================================
        // 3. COMPARAR CÓDIGO
        // ======================================

        if (

            String(
                usuario.codigoverificacion
            ).trim()

            !==

            String(
                codigo
            ).trim()

        ) {

            return res.status(400).json({

                error:
                    "El código de verificación es incorrecto"

            });

        }


        // ======================================
        // 4. VALIDAR EXPIRACIÓN
        // ======================================

        const ahora =
            new Date();


        const expiracion =
            new Date(

                usuario.codigoVerificacionExpiracion

            );


        if (
            ahora > expiracion
        ) {

            return res.status(400).json({

                error:
                    "El código ha expirado. Por favor solicita uno nuevo"

            });

        }


        // ======================================
        // 5. VERIFICAR LA CUENTA
        // ======================================

        const {
            error: errorUpdate
        } = await supabase

            .from("usuarios")

            .update({

                isverified:
                    true,

                codigoverificacion:
                    null,

                codigoVerificacionExpiracion:
                    null

            })

            .eq(
                "id",
                usuario.id
            );


        if (errorUpdate) {

            return res.status(500).json({

                error:
                    "Error al actualizar el estado de verificación"

            });

        }


        // ======================================
        // RESPUESTA EXITOSA
        // ======================================

        return res.status(200).json({

            mensaje:
                "Cuenta verificada exitosamente. Ya puedes iniciar sesión en El Rincón de Adri."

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

        if (!usuario) {
            return res.status(404).json({
                error: "No existe una cuenta registrada con ese correo"
            });
        }

        if (usuario.isverified) {
            return res.status(400).json({
                error: "La cuenta ya se encuentra verificada"
            });
        }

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
            usuario.correo,
            usuario.nombre,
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