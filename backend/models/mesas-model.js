import { supabase } from "../config/supabase.js";


// ==========================================
// MESAS
// ==========================================


// ==========================================
// OBTENER TODAS LAS MESAS
// ==========================================

export const listarMesas = async () => {

    const {
        data,
        error
    } = await supabase

        .from("mesas")

        .select("*")

        .order("numero", {
            ascending: true
        });


    return {

        data,
        error

    };

};


// ==========================================
// OBTENER UNA MESA POR ID
// ==========================================

export const obtenerMesaPorId = async (
    id
) => {

    const {
        data,
        error
    } = await supabase

        .from("mesas")

        .select("*")

        .eq("id", id)

        .maybeSingle();


    return {

        data,
        error

    };

};


// ==========================================
// CREAR MESA
// ==========================================

export const crearMesa = async (
    numero,
    estado = "Libre"
) => {

    const {
        data,
        error
    } = await supabase

        .from("mesas")

        .insert({

            numero,
            estado

        })

        .select("*")

        .single();


    return {

        data,
        error

    };

};


// ==========================================
// ACTUALIZAR MESA
// ==========================================

export const actualizarMesa = async (
    id,
    datos
) => {

    const {
        data,
        error
    } = await supabase

        .from("mesas")

        .update(datos)

        .eq("id", id)

        .select("*")

        .single();


    return {

        data,
        error

    };

};


// ==========================================
// ELIMINAR MESA
// ==========================================

export const eliminarMesa = async (
    id
) => {

    const {
        data,
        error
    } = await supabase

        .from("mesas")

        .delete()

        .eq("id", id)

        .select("*")

        .maybeSingle();


    return {

        data,
        error

    };

};