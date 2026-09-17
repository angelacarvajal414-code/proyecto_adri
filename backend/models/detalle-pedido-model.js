import { supabase } from "../config/supabase.js";

// ==========================================
// CREAR DETALLE DE PEDIDO
// ==========================================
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
export const obtenerDetallesPorPedido = async (pedido_id) => {
    const { data, error } = await supabase
        .from("detalle_pedido")
        .select("*")
        .eq("pedido_id", pedido_id);

    return { data, error };
};

// ==========================================
// OBTENER DETALLE POR ID
// ==========================================
export const obtenerDetallePorId = async (id) => {
    const { data, error } = await supabase
        .from("detalle_pedido")
        .select("*")
        .eq("id", id)
        .maybeSingle();

    return { data, error };
};

// ==========================================
// ACTUALIZAR DETALLE DE PEDIDO
// ==========================================
export const actualizarDetallePedido = async (
    id,
    updatedFields
) => {
    const { data, error } = await supabase
        .from("detalle_pedido")
        .update(updatedFields)
        .eq("id", id)
        .select("*")
        .maybeSingle();

    return { data, error };
};

// ==========================================
// ELIMINAR DETALLE DE PEDIDO
// ==========================================
export const eliminarDetallePedido = async (id) => {
    const { data, error } = await supabase
        .from("detalle_pedido")
        .delete()
        .eq("id", id)
        .select("*")
        .maybeSingle();

    return { data, error };
};

// ==========================================
// OBTENER DETALLES CON INFORMACIÓN DEL MENÚ
// Y DEL PRODUCTO
// ==========================================
export const obtenerDetallesPedidoConProductos = async (pedido_id) => {
    const { data, error } = await supabase
        .from("detalle_pedido")
        .select(`
            id,
            pedido_id,
            menu_id,
            cantidad,
            subtotal,
            menu (
                id,
                producto_id,
                categoria_id,
                disponible,
                productos (
                    id_producto,
                    nombre,
                    descripcion,
                    precio,
                    imagen,
                    stock,
                    disponibilidad
                )
            )
        `)
        .eq("pedido_id", pedido_id);

    return { data, error };
};