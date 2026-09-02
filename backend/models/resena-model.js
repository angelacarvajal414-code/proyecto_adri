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

export const obtenerResenaPorId = async (id_resena) => {

    const {
        data,
        error
    } = await supabase
        .from("resenas")
        .select("*")
        .eq("id_resena", id_resena)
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

export const obtenerResenasPorUsuario = async (id_usuario) => {

    const {
        data,
        error
    } = await supabase
        .from("resenas")
        .select("*")
        .eq("id_usuario", id_usuario)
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
    id_resena,
    updatedFields
) => {

    const {
        data,
        error
    } = await supabase
        .from("resenas")
        .update(updatedFields)
        .eq("id_resena", id_resena)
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

export const eliminarResena = async (id_resena) => {

    const {
        data,
        error
    } = await supabase
        .from("resenas")
        .delete()
        .eq("id_resena", id_resena)
        .select("*")
        .maybeSingle();

    return {
        data,
        error
    };

};