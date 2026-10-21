import { supabase } from "../config/supabase.js";

// ==========================================
// CREAR PEDIDO
// ==========================================
export const crearPedido = async (pedido) => {
    const { data, error } = await supabase
        .from("pedidos")
        .insert(pedido)
        .select("*")
        .single();

    return { data, error };
};

// ==========================================
// OBTENER TODOS LOS PEDIDOS
// ==========================================
export const obtenerPedidos = async () => {
    const { data, error } = await supabase
        .from("pedidos")
        .select(`
            id,
            cliente_id,
            mesero_id,
            mesa_id,
            estado,
            total,
            fecha,
            mesas (
                id,
                numero,
                estado
            )
        `)
        .order("fecha", {
            ascending: false
        });

    return { data, error };
};

// ==========================================
// OBTENER PEDIDO POR ID
// ==========================================
export const obtenerPedidoPorId = async (id) => {
    const { data, error } = await supabase
        .from("pedidos")
        .select(`
            id,
            cliente_id,
            mesero_id,
            mesa_id,
            estado,
            total,
            fecha,
            mesas (
                id,
                numero,
                estado
            )
        `)
        .eq("id", id)
        .maybeSingle();

    return { data, error };
};

// ==========================================
// OBTENER PEDIDOS DE UN USUARIO
// ==========================================
export const obtenerPedidosPorUsuario = async (cliente_id) => {
    const { data, error } = await supabase
        .from("pedidos")
        .select(`
            id,
            cliente_id,
            mesero_id,
            mesa_id,
            estado,
            total,
            fecha,
            mesas (
                id,
                numero,
                estado
            )
        `)
        .eq("cliente_id", cliente_id)
        .order("fecha", {
            ascending: false
        });

    return { data, error };
};

// ==========================================
// ACTUALIZAR ESTADO DEL PEDIDO
// ==========================================
export const actualizarEstadoPedido = async (
    id,
    estado,
    estadoActual
) => {
    let consulta = supabase
        .from("pedidos")
        .update({ estado })
        .eq("id", id);
    if (estadoActual !== undefined) {
        consulta = consulta.eq("estado", estadoActual);
    }
    const { data, error } = await consulta
        .select("*")
        .maybeSingle();

    return { data, error };
};

// ==========================================
// ACTUALIZAR TOTAL DEL PEDIDO
// ==========================================
export const actualizarTotalPedido = async (
    id,
    total
) => {
    const { data, error } = await supabase
        .from("pedidos")
        .update({ total })
        .eq("id", id)
        .select("*")
        .maybeSingle();

    return { data, error };
};

// ==========================================
// OBTENER PEDIDO ACTIVO DEL USUARIO
// ==========================================
export const obtenerPedidoActivoPorUsuario = async (cliente_id) => {
    const { data, error } = await supabase
        .from("pedidos")
        .select(`
            id,
            cliente_id,
            mesero_id,
            mesa_id,
            estado,
            total,
            fecha,
            mesas (
                id,
                numero,
                estado
            )
        `)
        .eq("cliente_id", cliente_id)
        .in("estado", [
            "Pendiente",
            "Preparando",
            "Listo",
            "En camino"
        ])
        .order("fecha", {
            ascending: false
        })
        .limit(1)
        .maybeSingle();

    return { data, error };
};