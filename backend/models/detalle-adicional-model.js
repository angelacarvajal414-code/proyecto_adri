import { supabase } from "../config/supabase.js";

// ==========================================
// CREAR ADICIONAL PARA UN DETALLE DE PEDIDO
// ==========================================
export const crearDetalleAdicional = async (adicional) => {
    const { data, error } = await supabase
        .from("pedido_adicional")
        .insert(adicional)
        .select("*")
        .single();

    return { data, error };
};

// ==========================================
// CREAR VARIOS ADICIONALES
// ==========================================
export const crearDetallesAdicionales = async (adicionales) => {
    const { data, error } = await supabase
        .from("pedido_adicional")
        .insert(adicionales)
        .select("*");

    return { data, error };
};

// ==========================================
// OBTENER ADICIONALES DE UN DETALLE
// ==========================================
export const obtenerAdicionalesPorDetalle = async (detalle_pedido_id) => {
    const { data, error } = await supabase
        .from("pedido_adicional")
        .select(`
            id,
            detalle_pedido_id,
            adicional_id,
            cantidad,
            adicionales (
                id,
                nombre,
                precio
            )
        `)
        .eq("detalle_pedido_id", detalle_pedido_id);

    return { data, error };
};

// ==========================================
// OBTENER ADICIONAL POR ID
// ==========================================
export const obtenerAdicionalPorId = async (id) => {
    const { data, error } = await supabase
        .from("pedido_adicional")
        .select(`
            id,
            detalle_pedido_id,
            adicional_id,
            cantidad,
            adicionales (
                id,
                nombre,
                precio
            )
        `)
        .eq("id", id)
        .maybeSingle();

    return { data, error };
};

// ==========================================
// ACTUALIZAR ADICIONAL
// ==========================================
export const actualizarDetalleAdicional = async (
    id,
    updatedFields
) => {
    const { data, error } = await supabase
        .from("pedido_adicional")
        .update(updatedFields)
        .eq("id", id)
        .select("*")
        .maybeSingle();

    return { data, error };
};

// ==========================================
// ELIMINAR ADICIONAL
// ==========================================
export const eliminarDetalleAdicional = async (id) => {
    const { data, error } = await supabase
        .from("pedido_adicional")
        .delete()
        .eq("id", id)
        .select("*")
        .maybeSingle();

    return { data, error };
};