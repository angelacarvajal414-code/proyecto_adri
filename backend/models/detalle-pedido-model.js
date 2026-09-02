import { supabase } from "../config/supabase.js";

// CREAR DETALLE DE PEDIDO

export const crearDetallePedido = async (detalle) => {
    const { data, error } = await supabase
        .from("detalle_pedido")
        .insert(detalle)
        .select("*")
        .single();
    return { data, error };
};
    

// ==========================================
// CREAR VARIOS DETALLES DE PEDIDO
// ==========================================

export const crearDetallesPedido = async (detalles) => {

    const { data, error } = await supabase
        .from("detalle_pedido")
        .insert(detalles)
        .select("*");

    return { data, error };

};


// ==========================================
// OBTENER DETALLES DE UN PEDIDO
// ==========================================

export const obtenerDetallesPorPedido = async (id_pedido) => {

    const { data, error } = await supabase
        .from("detalle_pedido")
        .select("*")
        .eq("id_pedido", id_pedido);

    return { data, error };

};


// ==========================================
// OBTENER DETALLE POR ID
// ==========================================

export const obtenerDetallePorId = async (id_detalle) => {

    const { data, error } = await supabase
        .from("detalle_pedido")
        .select("*")
        .eq("id_detalle", id_detalle)
        .maybeSingle();

    return { data, error };

};


// ==========================================
// ACTUALIZAR DETALLE
// ==========================================

export const actualizarDetallePedido = async (
    id_detalle,
    updatedFields
) => {

    const { data, error } = await supabase
        .from("detalle_pedido")
        .update(updatedFields)
        .eq("id_detalle", id_detalle)
        .select("*")
        .maybeSingle();

    return { data, error };

};


// ==========================================
// ELIMINAR DETALLE
// ==========================================

export const eliminarDetallePedido = async (id_detalle) => {

    const { data, error } = await supabase
        .from("detalle_pedido")
        .delete()
        .eq("id_detalle", id_detalle)
        .select("*")
        .maybeSingle();

    return { data, error };

};

// ==========================================
// OBTENER DETALLES DEL PEDIDO CON PRODUCTOS
// ==========================================

export const obtenerDetallesPedidoConProductos = async (id_pedido) => {

    const {
        data,
        error
    } = await supabase
        .from("detalle_pedido")
        .select(`
            id_detalle,
            id_pedido,
            id_producto,
            cantidad,
            precio_unitario,
            subtotal,
            productos (
                nombre,
                descripcion
            )
        `)
        .eq("id_pedido", id_pedido);

    return {
        data,
        error
    };

};