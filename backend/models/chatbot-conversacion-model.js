import { supabase } from "../config/supabase.js";


// ==========================================
// CREAR CONVERSACIÓN
// ==========================================

export const crearConversacion = async (id_usuario) => {

    const {
        data,
        error
    } = await supabase
        .from("chatbot_conversaciones")
        .insert({
            id_usuario: id_usuario || null,
            estado: "activa"
        })
        .select("*")
        .single();

    return {
        data,
        error
    };

};


// ==========================================
// OBTENER CONVERSACIÓN POR ID
// ==========================================

export const obtenerConversacionPorId = async (
    id_conversacion
) => {

    const {
        data,
        error
    } = await supabase
        .from("chatbot_conversaciones")
        .select("*")
        .eq(
            "id_conversacion",
            id_conversacion
        )
        .maybeSingle();

    return {
        data,
        error
    };

};


// ==========================================
// OBTENER CONVERSACIONES DEL USUARIO
// ==========================================

export const obtenerConversacionesPorUsuario = async (
    id_usuario
) => {

    const {
        data,
        error
    } = await supabase
        .from("chatbot_conversaciones")
        .select("*")
        .eq("id_usuario", id_usuario)
        .order("fecha_inicio", {
            ascending: false
        });

    return {
        data,
        error
    };

};


// ==========================================
// OBTENER CONVERSACIONES ACTIVAS
// ==========================================

export const obtenerConversacionesActivas = async (
    id_usuario
) => {

    const {
        data,
        error
    } = await supabase
        .from("chatbot_conversaciones")
        .select("*")
        .eq("id_usuario", id_usuario)
        .eq("estado", "activa")
        .order("fecha_inicio", {
            ascending: false
        });

    return {
        data,
        error
    };

};


// ==========================================
// FINALIZAR CONVERSACIÓN
// ==========================================

export const finalizarConversacion = async (
    id_conversacion
) => {

    const {
        data,
        error
    } = await supabase
        .from("chatbot_conversaciones")
        .update({
            estado: "finalizada",
            fecha_fin: new Date().toISOString()
        })
        .eq(
            "id_conversacion",
            id_conversacion
        )
        .select("*")
        .maybeSingle();

    return {
        data,
        error
    };

};