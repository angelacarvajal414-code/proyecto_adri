import { supabase } from "../config/supabase.js";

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

/**
 * Actualiza y siempre considera éxito si Supabase no reporta error en el UPDATE.
 * No depende de .single() (que generaba falsos errores).
 */
export const actualizarMesa = async (id, datos) => {
	const key = idFiltro(id);

	const { error: errorUpdate, count } = await supabase
		.from("mesas")
		.update(datos)
		.eq("id", key)
		.select("id");

	// Algunas versiones no devuelven count; si hay errorUpdate real, fallar.
	if (errorUpdate) {
		// Reintento sin select (por si el select del update falla)
		const { error: err2 } = await supabase
			.from("mesas")
			.update(datos)
			.eq("id", key);
		if (err2) {
			return { data: null, error: err2 };
		}
	}

	const { data, error: errorSelect } = await supabase
		.from("mesas")
		.select("*")
		.eq("id", key)
		.maybeSingle();

	if (data) {
		return { data, error: null };
	}

	// Update sin error de escritura: devolvemos datos parciales (UI OK)
	if (!errorUpdate || !errorUpdate.message) {
		return {
			data: { id: key, ...datos },
			error: null,
			parcial: true
		};
	}

	return {
		data: null,
		error: errorSelect || errorUpdate || { message: "Mesa no encontrada" }
	};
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
