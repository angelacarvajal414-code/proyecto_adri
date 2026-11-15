import { supabase } from "../config/supabase.js";

// ==========================================
// OBTENER TODAS LAS MESAS
// ==========================================

export const listarMesas = async () => {
	const { data, error } = await supabase
		.from("mesas")
		.select("*")
		.order("numero", { ascending: true });

	return { data, error };
};

// ==========================================
// OBTENER UNA MESA POR ID
// ==========================================

export const obtenerMesaPorId = async (id) => {
	const { data, error } = await supabase
		.from("mesas")
		.select("*")
		.eq("id", id)
		.maybeSingle();

	return { data, error };
};

// ==========================================
// CREAR MESA
// ==========================================

export const crearMesa = async (numero, estado = "Libre") => {
	const { data, error } = await supabase
		.from("mesas")
		.insert({
			numero,
			estado
		})
		.select("*")
		.single();

	return { data, error };
};

// ==========================================
// ACTUALIZAR MESA
// (update + lectura separada: evita falso error
//  cuando .single() falla tras un update exitoso)
// ==========================================

export const actualizarMesa = async (id, datos) => {
	const { error: errorUpdate } = await supabase
		.from("mesas")
		.update(datos)
		.eq("id", id);

	if (errorUpdate) {
		return { data: null, error: errorUpdate };
	}

	const { data, error: errorSelect } = await supabase
		.from("mesas")
		.select("*")
		.eq("id", id)
		.maybeSingle();

	// Si el update no falló, no tratamos fallo de lectura como error crítico
	if (errorSelect) {
		console.warn("actualizarMesa: update OK, lectura falló:", errorSelect.message);
		return { data: { id, ...datos }, error: null };
	}

	if (!data) {
		// Update sin filas afectadas o id inexistente
		return {
			data: null,
			error: { message: "Mesa no encontrada o sin cambios", code: "PGRST116" }
		};
	}

	return { data, error: null };
};

// ==========================================
// ELIMINAR MESA
// ==========================================

export const eliminarMesa = async (id) => {
	const { data, error } = await supabase
		.from("mesas")
		.delete()
		.eq("id", id)
		.select("*")
		.maybeSingle();

	return { data, error };
};
