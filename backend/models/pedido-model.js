import { supabase } from "../config/supabase.js";
import { emitPedidoCreado, emitPedidoEstado } from "../realtime/hub.js";

const SELECT_PEDIDO = `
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
`;

export const crearPedido = async (pedido) => {
	const { data, error } = await supabase
		.from("pedidos")
		.insert(pedido)
		.select("*")
		.single();

	if (!error && data) {
		try {
			emitPedidoCreado(data);
		} catch (_) {}
	}

	return { data, error };
};

export const obtenerPedidos = async () => {
	const { data, error } = await supabase
		.from("pedidos")
		.select(SELECT_PEDIDO)
		.order("fecha", { ascending: false });
	return { data, error };
};

export const obtenerPedidoPorId = async (id) => {
	const { data, error } = await supabase
		.from("pedidos")
		.select(SELECT_PEDIDO)
		.eq("id", id)
		.maybeSingle();
	return { data, error };
};

export const obtenerPedidosPorUsuario = async (cliente_id) => {
	const { data, error } = await supabase
		.from("pedidos")
		.select(SELECT_PEDIDO)
		.eq("cliente_id", cliente_id)
		.order("fecha", { ascending: false });
	return { data, error };
};

export const actualizarEstadoPedido = async (id, estado, estadoActual) => {
	let consulta = supabase.from("pedidos").update({ estado }).eq("id", id);
	if (estadoActual !== undefined) {
		consulta = consulta.eq("estado", estadoActual);
	}
	const { data, error } = await consulta.select("*").maybeSingle();

	if (!error && data) {
		try {
			emitPedidoEstado({ id: data.id, estado: data.estado, pedido: data });
		} catch (_) {}
	}

	return { data, error };
};

export const actualizarTotalPedido = async (id, total) => {
	const { data, error } = await supabase
		.from("pedidos")
		.update({ total })
		.eq("id", id)
		.select("*")
		.maybeSingle();
	return { data, error };
};

export const obtenerPedidoActivoPorUsuario = async (cliente_id) => {
	const { data, error } = await supabase
		.from("pedidos")
		.select(SELECT_PEDIDO)
		.eq("cliente_id", cliente_id)
		.in("estado", ["Pendiente", "Preparando", "Listo", "En camino"])
		.order("fecha", { ascending: false })
		.limit(1)
		.maybeSingle();
	return { data, error };
};
