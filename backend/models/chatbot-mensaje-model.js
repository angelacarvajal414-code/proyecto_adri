import { supabase } from "../config/supabase.js";


// ==========================================
// CREAR MENSAJE
// ==========================================

export const crearMensaje = async (mensaje) => {

    const {
        data,
        error
    } = await supabase
        .from("chatbot_mensajes")
        .insert(mensaje)
        .select("*")
        .single();

    return {
        data,
        error
    };

};


// ==========================================
// OBTENER MENSAJES DE UNA CONVERSACIÓN
// ==========================================

export const obtenerMensajesPorConversacion = async (
    id_conversacion
) => {

    const {
        data,
        error
    } = await supabase
        .from("chatbot_mensajes")
        .select("*")
        .eq(
            "id_conversacion",
            id_conversacion
        )
        .order("fecha", {
            ascending: true
        });

    return {
        data,
        error
    };

};


// ==========================================
// OBTENER MENSAJE POR ID
// ==========================================

export const obtenerMensajePorId = async (
    id_mensaje
) => {

    const {
        data,
        error
    } = await supabase
        .from("chatbot_mensajes")
        .select("*")
        .eq(
            "id_mensaje",
            id_mensaje
        )
        .maybeSingle();

    return {
        data,
        error
    };

};