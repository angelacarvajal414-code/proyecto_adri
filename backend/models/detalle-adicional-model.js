import { supabase } from "../config/supabase.js";

// CREAR ADICIONAL

export const crearDetalleAdicional = async (adicional) => {
    const { data, error } = await supabase
        .from("detalle_adicional")
        .insert(adicional)
        .select("*")
        .single();
    return { data, error };
};



// CREAR VARIOS ADICIONALES

export const crearDetallesAdicionales = async (
    adicionales
) => {
    const { data, error } = await supabase
        .from("detalle_adicional")
        .insert(adicionales)
        .select("*");
    return { data, error };
};


// OBTENER ADICIONALES DE UN DETALLE

export const obtenerAdicionalesPorDetalle = async (
    id_detalle
) => {
    const { data, error } = await supabase
        .from("detalle_adicional")
        .select("*")
        .eq("id_detalle", id_detalle);
    return { data, error };
};


// OBTENER ADICIONAL POR ID

export const obtenerAdicionalPorId = async (
    id_detalle_adicional
) => {
    const { data, error } = await supabase
        .from("detalle_adicional")
        .select("*")
        .eq(
            "id_detalle_adicional",
            id_detalle_adicional
        )
        .maybeSingle();
    return { data, error };
};

// ACTUALIZAR ADICIONAL

export const actualizarDetalleAdicional = async (
    id_detalle_adicional,
    updatedFields
) => {
    const { data, error } = await supabase
        .from("detalle_adicional")
        .update(updatedFields)
        .eq(
            "id_detalle_adicional",
            id_detalle_adicional
        )
        .select("*")
        .maybeSingle();
    return { data, error };
};

// ELIMINAR ADICIONAL

export const eliminarDetalleAdicional = async (
    id_detalle_adicional
) => {
    const { data, error } = await supabase
        .from("detalle_adicional")
        .delete()
        .eq(
            "id_detalle_adicional",
            id_detalle_adicional
        )
        .select("*")
        .maybeSingle();
    return { data, error };
};