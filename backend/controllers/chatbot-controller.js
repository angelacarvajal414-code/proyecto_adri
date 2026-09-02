import {crearConversacion, obtenerConversacionPorId, obtenerConversacionesPorUsuario, obtenerConversacionesActivas, finalizarConversacion} from "../models/chatbot-conversacion-model.js";
import {crearMensaje, obtenerMensajesPorConversacion} from "../models/chatbot-mensaje-model.js";
import {procesarMensaje} from "../services/chatbot-service.js";


// ==========================================
// CREAR CONVERSACIÓN
// ==========================================

export const crear = async (req, res) => {

    try {

        // El usuario sale del JWT
        const id_usuario =
            req.usuario.id_usuario;


        const {
            data,
            error
        } = await crearConversacion(
            id_usuario
        );


        if (error) {

            return res.status(400).json({
                error:
                    error.message
            });

        }


        return res.status(201).json({

            mensaje:
                "Conversación creada correctamente",

            conversacion:
                data

        });


    } catch (error) {

        console.error(
            "Error al crear conversación:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// MIS CONVERSACIONES
// ==========================================

export const misConversaciones = async (
    req,
    res
) => {

    try {

        const id_usuario =
            req.usuario.id_usuario;


        const {
            data,
            error
        } = await obtenerConversacionesPorUsuario(
            id_usuario
        );


        if (error) {

            return res.status(500).json({
                error:
                    error.message
            });

        }


        return res.status(200).json({

            conversaciones:
                data

        });


    } catch (error) {

        console.error(
            "Error al obtener conversaciones:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// OBTENER CONVERSACIÓN
// ==========================================

export const obtener = async (req, res) => {

    try {

        const { id } = req.params;

        const id_usuario =
            req.usuario.id_usuario;


        // ======================================
        // BUSCAR CONVERSACIÓN
        // ======================================

        const {
            data: conversacion,
            error
        } = await obtenerConversacionPorId(id);


        if (error) {

            return res.status(500).json({
                error:
                    error.message
            });

        }


        if (!conversacion) {

            return res.status(404).json({
                error:
                    "Conversación no encontrada"
            });

        }


        // ======================================
        // VERIFICAR PROPIETARIO
        // ======================================

        if (
            conversacion.id_usuario !== id_usuario
        ) {

            return res.status(403).json({
                error:
                    "No tienes permiso para consultar esta conversación"
            });

        }


        // ======================================
        // OBTENER MENSAJES
        // ======================================

        const {
            data: mensajes,
            error: errorMensajes
        } = await obtenerMensajesPorConversacion(
            id
        );


        if (errorMensajes) {

            return res.status(500).json({
                error:
                    errorMensajes.message
            });

        }


        return res.status(200).json({

            conversacion: {

                ...conversacion,

                mensajes:
                    mensajes || []

            }

        });


    } catch (error) {

        console.error(
            "Error al obtener conversación:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// OBTENER CONVERSACIONES ACTIVAS
// ==========================================

export const activas = async (req, res) => {

    try {

        const id_usuario =
            req.usuario.id_usuario;


        const {
            data,
            error
        } = await obtenerConversacionesActivas(
            id_usuario
        );


        if (error) {

            return res.status(500).json({
                error:
                    error.message
            });

        }


        return res.status(200).json({

            conversaciones:
                data

        });


    } catch (error) {

        console.error(
            "Error al obtener conversaciones activas:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// FINALIZAR CONVERSACIÓN
// ==========================================

export const finalizar = async (req, res) => {

    try {

        const { id } = req.params;

        const id_usuario =
            req.usuario.id_usuario;


        // ======================================
        // BUSCAR CONVERSACIÓN
        // ======================================

        const {
            data: conversacion,
            error: errorBusqueda
        } = await obtenerConversacionPorId(id);


        if (errorBusqueda) {

            return res.status(500).json({
                error:
                    errorBusqueda.message
            });

        }


        if (!conversacion) {

            return res.status(404).json({
                error:
                    "Conversación no encontrada"
            });

        }


        // ======================================
        // VERIFICAR PROPIETARIO
        // ======================================

        if (
            conversacion.id_usuario !== id_usuario
        ) {

            return res.status(403).json({
                error:
                    "No tienes permiso para finalizar esta conversación"
            });

        }


        // ======================================
        // VERIFICAR ESTADO
        // ======================================

        if (
            conversacion.estado === "finalizada"
        ) {

            return res.status(400).json({
                error:
                    "La conversación ya está finalizada"
            });

        }


        // ======================================
        // FINALIZAR
        // ======================================

        const {
            data,
            error
        } = await finalizarConversacion(id);


        if (error) {

            return res.status(400).json({
                error:
                    error.message
            });

        }


        return res.status(200).json({

            mensaje:
                "Conversación finalizada correctamente",

            conversacion:
                data

        });


    } catch (error) {

        console.error(
            "Error al finalizar conversación:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// ENVIAR MENSAJE
// ==========================================

export const enviarMensaje = async (
    req,
    res
) => {

    try {

        const { id } = req.params;

        const {
            mensaje
        } = req.body;

        const id_usuario =
            req.usuario.id_usuario;


        // ======================================
        // VALIDAR MENSAJE
        // ======================================

        if (
            !mensaje ||
            typeof mensaje !== "string" ||
            !mensaje.trim()
        ) {

            return res.status(400).json({
                error:
                    "El mensaje es obligatorio"
            });

        }


        // ======================================
        // BUSCAR CONVERSACIÓN
        // ======================================

        const {
            data: conversacion,
            error: errorConversacion
        } = await obtenerConversacionPorId(id);


        if (errorConversacion) {

            return res.status(500).json({
                error:
                    errorConversacion.message
            });

        }


        if (!conversacion) {

            return res.status(404).json({
                error:
                    "Conversación no encontrada"
            });

        }


        // ======================================
        // VERIFICAR PROPIETARIO
        // ======================================

        if (
            conversacion.id_usuario !== id_usuario
        ) {

            return res.status(403).json({
                error:
                    "No tienes permiso para enviar mensajes en esta conversación"
            });

        }


        // ======================================
        // VERIFICAR ESTADO
        // ======================================

        if (
            conversacion.estado === "finalizada"
        ) {

            return res.status(400).json({
                error:
                    "No puedes enviar mensajes en una conversación finalizada"
            });

        }


        // ======================================
        // GUARDAR MENSAJE DEL USUARIO
        // ======================================

        const {
            data: mensajeCreado,
            error: errorMensaje
        } = await crearMensaje({

            id_conversacion:
                id,

            remitente:
                "usuario",

            mensaje:
                mensaje.trim()

        });


        if (errorMensaje) {

            return res.status(400).json({
                error:
                    errorMensaje.message
            });

        }


        // ======================================
        // RESPUESTA TEMPORAL DEL BOT
        // ======================================

        const respuestaBot =
            await procesarMensaje(mensaje, id_usuario);


        // ======================================
        // GUARDAR RESPUESTA DEL BOT
        // ======================================

        const {
            data: mensajeBot,
            error: errorBot
        } = await crearMensaje({

            id_conversacion:
                id,

            remitente:
                "bot",

            mensaje:
                respuestaBot

        });


        if (errorBot) {

            return res.status(400).json({
                error:
                    errorBot.message
            });

        }


        // ======================================
        // RESPUESTA
        // ======================================

        return res.status(201).json({

            mensaje:
                "Mensaje enviado correctamente",

            usuario:
                mensajeCreado,

            bot:
                mensajeBot

        });


    } catch (error) {

        console.error(
            "Error al enviar mensaje:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};