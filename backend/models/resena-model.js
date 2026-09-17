import { supabase } from "../config/supabase.js";


// ==========================================
// CREAR RESEÑA
// ==========================================

export const crearResena = async (resena) => {

    const {
        data,
        error
    } = await supabase
        .from("resenas")
        .insert(resena)
        .select("*")
        .single();

    return {
        data,
        error
    };

};


// ==========================================
// OBTENER TODAS LAS RESEÑAS
// ==========================================

export const obtenerResenas = async () => {

    const {
        data,
        error
    } = await supabase
        .from("resenas")
        .select("*")
        .order("fecha", {
            ascending: false
        });

    return {
        data,
        error
    };

};


// ==========================================
// OBTENER RESEÑA POR ID
// ==========================================

export const obtenerResenaPorId = async (id) => {

    const {
        data,
        error
    } = await supabase
        .from("resenas")
        .select("*")
        .eq("id", id)
        .maybeSingle();

    return {
        data,
        error
    };

};


// ==========================================
// OBTENER RESEÑAS DE UN PRODUCTO
// ==========================================

export const obtenerResenasPorProducto = async (id_producto) => {

    const {
        data,
        error
    } = await supabase
        .from("resenas")
        .select("*")
        .eq("id_producto", id_producto)
        .order("fecha", {
            ascending: false
        });

    return {
        data,
        error
    };

};


// ==========================================
// OBTENER RESEÑAS DEL USUARIO
// ==========================================

export const obtenerResenasPorUsuario = async (cliente_id) => {

    const {
        data,
        error
    } = await supabase
        .from("resenas")
        .select("*")
        .eq("cliente_id", cliente_id)
        .order("fecha", {
            ascending: false
        });

    return {
        data,
        error
    };

};


// ==========================================
// ACTUALIZAR RESEÑA
// ==========================================

export const actualizarResena = async (
    id,
    updatedFields
) => {

    const {
        data,
        error
    } = await supabase
        .from("resenas")
        .update(updatedFields)
        .eq("id", id)
        .select("*")
        .maybeSingle();

    return {
        data,
        error
    };

};


// ==========================================
// ELIMINAR RESEÑA
// ==========================================

export const eliminarResena = async (id) => {

    const {
        data,
        error
    } = await supabase
        .from("resenas")
        .delete()
        .eq("id", id)
        .select("*")
        .maybeSingle();

    return {
        data,
        error
    };

};