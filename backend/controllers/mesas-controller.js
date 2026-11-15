import {
	listarMesas,
	obtenerMesaPorId,
	crearMesa,
	actualizarMesa,
	eliminarMesa
} from "../models/mesas-model.js";

export const obtenerMesas = async (req, res) => {
	try {
		const { data, error } = await listarMesas();
		if (error) {
			console.error("Error al listar mesas:", error);
			return res.status(500).json({ error: "Error al obtener las mesas" });
		}
		return res.status(200).json({ mesas: data });
	} catch (error) {
		console.error("Error en obtenerMesas:", error);
		return res.status(500).json({ error: "Error interno del servidor" });
	}
};

export const obtenerMesa = async (req, res) => {
	try {
		const { id } = req.params;
		const { data, error } = await obtenerMesaPorId(id);
		if (error) {
			console.error("Error al obtener mesa:", error);
			return res.status(500).json({ error: "Error al consultar la mesa" });
		}
		if (!data) {
			return res.status(404).json({ error: "Mesa no encontrada" });
		}
		return res.status(200).json({ mesa: data });
	} catch (error) {
		console.error("Error en obtenerMesa:", error);
		return res.status(500).json({ error: "Error interno del servidor" });
	}
};

export const crear = async (req, res) => {
	try {
		const { numero, estado } = req.body;
		if (numero === undefined || numero === null) {
			return res.status(400).json({
				error: "El número de mesa es obligatorio"
			});
		}
		const { data, error } = await crearMesa(numero, estado || "Libre");
		if (error) {
			console.error("Error al crear mesa:", error);
			if (error.code === "23505") {
				return res.status(409).json({
					error: "Ya existe una mesa con ese número"
				});
			}
			return res.status(500).json({ error: "Error al crear la mesa" });
		}
		return res.status(201).json({
			mensaje: "Mesa creada correctamente",
			mesa: data
		});
	} catch (error) {
		console.error("Error en crear mesa:", error);
		return res.status(500).json({ error: "Error interno del servidor" });
	}
};

export const editar = async (req, res) => {
	try {
		const { id } = req.params;
		const { numero, estado } = req.body;

		if (numero === undefined && estado === undefined) {
			return res.status(400).json({
				error: "Debe enviar al menos un dato para actualizar"
			});
		}

		const datos = {};
		if (numero !== undefined) datos.numero = numero;
		if (estado !== undefined) datos.estado = estado;

		const { data, error } = await actualizarMesa(id, datos);

		if (error) {
			console.error("Error al actualizar mesa:", error);
			if (error.code === "23505") {
				return res.status(409).json({
					error: "Ya existe otra mesa con ese número"
				});
			}
			if (error.code === "PGRST116") {
				return res.status(404).json({ error: "Mesa no encontrada" });
			}
			return res.status(500).json({
				error: "Error al actualizar la mesa",
				detalle: error.message
			});
		}

		if (!data) {
			return res.status(404).json({ error: "Mesa no encontrada" });
		}

		// Siempre 200 si el update corrió bien
		return res.status(200).json({
			mensaje: "Mesa actualizada correctamente",
			mesa: data
		});
	} catch (error) {
		console.error("Error en editar mesa:", error);
		return res.status(500).json({ error: "Error interno del servidor" });
	}
};

export const eliminar = async (req, res) => {
	try {
		const { id } = req.params;
		const { data, error } = await eliminarMesa(id);
		if (error) {
			console.error("Error al eliminar mesa:", error);
			return res.status(500).json({ error: "Error al eliminar la mesa" });
		}
		if (!data) {
			return res.status(404).json({ error: "Mesa no encontrada" });
		}
		return res.status(200).json({
			mensaje: "Mesa eliminada correctamente",
			mesa: data
		});
	} catch (error) {
		console.error("Error en eliminar mesa:", error);
		return res.status(500).json({ error: "Error interno del servidor" });
	}
};
