import { supabase } from "../config/supabase.js";
import { emitMesaEstado } from "../realtime/hub.js";

function idFiltro(id) {
	const n = Number(id);
	if (!Number.isNaN(n) && String(n) === String(id).trim()) return n;
	return id;
}

export const listarMesas = async () => {
	const { data, error } = await supabase
		.from("mesas")
		.select("*")
		.order("numero", { ascending: true });
	return { data, error };
};

export const obtenerMesaPorId = async (id) => {
	const { data, error } = await supabase
		.from("mesas")
		.select("*")
		.eq("id", idFiltro(id))
		.maybeSingle();
	return { data, error };
};

export const crearMesa = async (numero, estado = "Libre") => {
	const { data, error } = await supabase
		.from("mesas")
		.insert({ numero, estado })
		.select("*")
		.single();
	return { data, error };
};

export const actualizarMesa = async (id, datos) => {
	const key = idFiltro(id);

	const { error: errorUpdate } = await supabase
		.from("mesas")
		.update(datos)
		.eq("id", key);

	if (errorUpdate) {
		const { error: err2 } = await supabase
			.from("mesas")
			.update(datos)
			.eq("id", key);
		if (err2) return { data: null, error: err2 };
	}

	const { data, error: errorSelect } = await supabase
		.from("mesas")
		.select("*")
		.eq("id", key)
		.maybeSingle();

	const mesa = data || { id: key, ...datos };

	try {
		emitMesaEstado({
			id: key,
			estado: mesa.estado,
			mesa
		});
	} catch (_) {}

	if (!data && errorSelect) {
		return { data: mesa, error: null, parcial: true };
	}

	return { data: mesa, error: null };
};

export const eliminarMesa = async (id) => {
	const { data, error } = await supabase
		.from("mesas")
		.delete()
		.eq("id", idFiltro(id))
		.select("*")
		.maybeSingle();
	return { data, error };
};
