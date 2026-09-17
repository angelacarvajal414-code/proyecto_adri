import { supabase } from "../config/supabase.js";


// ==========================================
// CREAR ADICIONAL
// ==========================================

export const crearAdicional = async (adicional) => {

    const { data, error } = await supabase
        .from("adicionales")
        .insert(adicional)
        .select("*")
        .single();

    return { data, error };
};


// ==========================================
// OBTENER TODOS LOS ADICIONALES
// ==========================================

export const obtenerAdicionales = async () => {

    const { data, error } = await supabase
        .from("adicionales")
        .select("*")
        .order("id", {
            ascending: true
        });

    return { data, error };
};


// ==========================================
// OBTENER ADICIONAL POR ID
// ==========================================

export const obtenerAdicionalPorId = async (id) => {

    const { data, error } = await supabase
        .from("adicionales")
        .select("*")
        .eq("id", id)
        .maybeSingle();

    return { data, error };
};


// ==========================================
// ACTUALIZAR ADICIONAL
// ==========================================

export const actualizarAdicional = async (
    id,
    updatedFields
) => {

    const { data, error } = await supabase
        .from("adicionales")
        .update(updatedFields)
        .eq("id", id)
        .select("*")
        .maybeSingle();

    return { data, error };
};


// ==========================================
// ELIMINAR ADICIONAL
// ==========================================

export const eliminarAdicional = async (id) => {

    const { data, error } = await supabase
        .from("adicionales")
        .delete()
        .eq("id", id)
        .select("*")
        .maybeSingle();

    return { data, error };
};