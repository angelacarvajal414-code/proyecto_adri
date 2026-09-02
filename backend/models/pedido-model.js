import { supabase } from "../config/supabase.js";

// CREAR PEDIDO

export const crearPedido = async (pedido) => {
    const { data, error } = await supabase
        .from("pedidos")
        .insert(pedido)
        .select("*")
        .single();
    return { data, error };
};

// OBTENER TODOS LOS PEDIDOS

export const obtenerPedidos = async () => {
    const { data, error } = await supabase
        .from("pedidos")
        .select("*")
        .order("fecha_pedido", {
            ascending: false
        });
    return { data, error };
};

// OBTENER PEDIDO POR ID

export const obtenerPedidoPorId = async (id_pedido) => {
    const { data, error } = await supabase
        .from("pedidos")
        .select("*")
        .eq("id_pedido", id_pedido)
        .maybeSingle();
    return { data, error };
};

// OBTENER PEDIDOS DE UN USUARIO

export const obtenerPedidosPorUsuario = async (id_usuario) => {
    const { data, error } = await supabase
        .from("pedidos")
        .select("*")
        .eq("id_usuario", id_usuario)
        .order("fecha_pedido", {
            ascending: false
        });
    return { data, error };
};

// ACTUALIZAR ESTADO DEL PEDIDO

export const actualizarEstadoPedido = async (
    id_pedido,
    estado
) => {
    const { data, error } = await supabase
        .from("pedidos")
        .update({
            estado
        })
        .eq("id_pedido", id_pedido)
        .select("*")
        .maybeSingle();
    return { data, error };
};

// ACTUALIZAR TOTAL DEL PEDIDO

export const actualizarTotalPedido = async (
    id_pedido,
    total
) => {
    const { data, error } = await supabase
        .from("pedidos")
        .update({
            total
        })
        .eq("id_pedido", id_pedido)
        .select("*")
        .maybeSingle();
    return { data, error };
};

// ==========================================
// OBTENER PEDIDO ACTIVO DEL USUARIO
// ==========================================

export const obtenerPedidoActivoPorUsuario = async (id_usuario) => {

    const {
        data,
        error
    } = await supabase
        .from("pedidos")
        .select(`
            id_pedido,
            numero_mesa,
            fecha_pedido,
            total,
            estado
        `)
        .eq("id_usuario", id_usuario)
        .in("estado", [
            "preparando",
            "en_camino"
        ])
        .order("fecha_pedido", {
            ascending: false
        })
        .limit(1)
        .maybeSingle();

    return {
        data,
        error
    };

};