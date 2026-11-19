import {
    crearProducto,
    obtenerProductos,
    obtenerProductosInventario,
    obtenerProductoPorId,
    actualizarProducto,
    eliminarProducto as eliminarProductoModel,
    actualizarStock as actualizarStockModel,
    obtenerProductosDisponibles as obtenerProductosDisponiblesModel
} from "../models/producto-model.js";

function parseCategoriaId(raw) {
    if (raw === undefined || raw === null || raw === "") return undefined;
    const cid = Number(raw);
    if (!Number.isFinite(cid) || cid <= 0) return undefined;
    return cid;
}

export const crear = async (req, res) => {
    try {
        const {
            nombre,
            descripcion,
            precio,
            stock,
            stock_minimo,
            disponibilidad,
            categoria_id,
            es_insumo
        } = req.body;

        const imagen_url = req.file ? req.file.path : null;

        if (!nombre || precio === undefined) {
            return res.status(400).json({ error: "Nombre y precio son obligatorios" });
        }
        if (!Number.isFinite(Number(precio)) || Number(precio) < 0) {
            return res.status(400).json({
                error: "El precio debe ser un número válido igual o mayor que cero"
            });
        }
        if (stock !== undefined && (!Number.isFinite(Number(stock)) || Number(stock) < 0)) {
            return res.status(400).json({
                error: "El stock debe ser un número válido igual o mayor que cero"
            });
        }
        if (stock_minimo !== undefined && (!Number.isFinite(Number(stock_minimo)) || Number(stock_minimo) < 0)) {
            return res.status(400).json({
                error: "El stock mínimo debe ser un número válido igual o mayor que cero"
            });
        }

        const payload = {
            nombre,
            descripcion: descripcion || null,
            precio: Number(precio),
            imagen: imagen_url,
            stock: stock !== undefined ? Number(stock) : 0,
            stock_minimo: stock_minimo !== undefined ? Number(stock_minimo) : 0,
            disponibilidad: disponibilidad !== undefined
                ? (disponibilidad === "true" || disponibilidad === true)
                : true,
            es_insumo: es_insumo === true || es_insumo === "true"
        };
        const cid = parseCategoriaId(categoria_id);
        if (cid !== undefined) payload.categoria_id = cid;

        const { data, error } = await crearProducto(payload);
        if (error) return res.status(400).json({ error: error.message });

        return res.status(201).json({
            mensaje: "Producto creado correctamente",
            producto: data ? data[0] : null
        });
    } catch (error) {
        console.error("Error al crear producto:", error);
        return res.status(500).json({ error: "Error interno del servidor" });
    }
};

export const listarProductos = async (req, res) => {
    try {
        const { data, error } = await obtenerProductos();
        if (error) return res.status(500).json({ error: error.message });
        return res.status(200).json({ productos: data });
    } catch (error) {
        console.error("Error al obtener productos:", error);
        return res.status(500).json({ error: "Error interno del servidor" });
    }
};

export const listarInventario = async (req, res) => {
    try {
        const { data, error } = await obtenerProductosInventario();
        if (error) return res.status(500).json({ error: error.message });
        return res.status(200).json({ productos: data });
    } catch (error) {
        console.error("Error al obtener productos del inventario:", error);
        return res.status(500).json({ error: "Error interno del servidor" });
    }
};

export const listarDisponibles = async (req, res) => {
    try {
        const { data, error } = await obtenerProductosDisponiblesModel();
        if (error) return res.status(500).json({ error: error.message });
        return res.status(200).json({ productos: data });
    } catch (error) {
        console.error("Error al obtener productos disponibles:", error);
        return res.status(500).json({ error: "Error interno del servidor" });
    }
};

export const obtenerProducto = async (req, res) => {
    try {
        const { id } = req.params;
        const { data, error } = await obtenerProductoPorId(id);
        if (error) return res.status(500).json({ error: error.message });
        if (!data) return res.status(404).json({ error: "Producto no encontrado" });
        return res.status(200).json({ producto: data });
    } catch (error) {
        console.error("Error al obtener producto:", error);
        return res.status(500).json({ error: "Error interno del servidor" });
    }
};

export const editarProducto = async (req, res) => {
    try {
        const { id } = req.params;
        const {
            nombre,
            descripcion,
            precio,
            stock_minimo,
            disponibilidad,
            stock,
            categoria_id
        } = req.body;

        const camposActualizar = {};
        if (req.file) camposActualizar.imagen = req.file.path;
        if (nombre !== undefined) camposActualizar.nombre = nombre;
        if (descripcion !== undefined) camposActualizar.descripcion = descripcion;
        if (precio !== undefined) {
            if (!Number.isFinite(Number(precio)) || Number(precio) < 0) {
                return res.status(400).json({
                    error: "El precio debe ser un número válido igual o mayor que cero"
                });
            }
            camposActualizar.precio = Number(precio);
        }
        if (stock !== undefined) {
            if (!Number.isFinite(Number(stock)) || Number(stock) < 0) {
                return res.status(400).json({
                    error: "El stock debe ser un número válido igual o mayor que cero"
                });
            }
            camposActualizar.stock = Number(stock);
        }
        if (stock_minimo !== undefined) {
            if (!Number.isFinite(Number(stock_minimo)) || Number(stock_minimo) < 0) {
                return res.status(400).json({
                    error: "El stock mínimo debe ser un número válido igual o mayor que cero"
                });
            }
            camposActualizar.stock_minimo = Number(stock_minimo);
        }
        if (disponibilidad !== undefined) {
            camposActualizar.disponibilidad =
                disponibilidad === "true" || disponibilidad === true;
        }
        if (categoria_id !== undefined) {
            const cid = parseCategoriaId(categoria_id);
            camposActualizar.categoria_id = cid === undefined ? null : cid;
        }

        if (Object.keys(camposActualizar).length === 0) {
            return res.status(400).json({ error: "No se enviaron campos para actualizar" });
        }

        const { data, error } = await actualizarProducto(id, camposActualizar);
        if (error) return res.status(400).json({ error: error.message });
        if (!data) return res.status(404).json({ error: "Producto no encontrado" });

        return res.status(200).json({
            mensaje: "Producto actualizado correctamente",
            producto: data
        });
    } catch (error) {
        console.error("Error al actualizar producto:", error);
        return res.status(500).json({ error: "Error interno del servidor" });
    }
};

export const eliminarProducto = async (req, res) => {
    try {
        const { id } = req.params;
        const { data, error } = await eliminarProductoModel(id);
        if (error) return res.status(400).json({ error: error.message });
        if (!data) return res.status(404).json({ error: "Producto no encontrado" });
        return res.status(200).json({
            mensaje: "Producto eliminado correctamente",
            producto: data
        });
    } catch (error) {
        console.error("Error al eliminar producto:", error);
        return res.status(500).json({ error: "Error interno del servidor" });
    }
};

export const actualizarStock = async (req, res) => {
    try {
        const { id } = req.params;
        const { stock } = req.body;
        if (stock === undefined) {
            return res.status(400).json({ error: "El stock es obligatorio" });
        }
        if (!Number.isFinite(Number(stock)) || Number(stock) < 0) {
            return res.status(400).json({
                error: "El stock debe ser un número válido igual o mayor que cero"
            });
        }
        const { data, error } = await actualizarStockModel(id, Number(stock));
        if (error) return res.status(400).json({ error: error.message });
        if (!data) return res.status(404).json({ error: "Producto no encontrado" });
        return res.status(200).json({
            mensaje: "Stock actualizado correctamente",
            producto: data
        });
    } catch (error) {
        console.error("Error al actualizar stock:", error);
        return res.status(500).json({ error: "Error interno del servidor" });
    }
};

export const cambiarDisponibilidad = async (req, res) => {
    try {
        const { id } = req.params;
        const { disponibilidad } = req.body;
        const nuevoEstado = disponibilidad === "true" || disponibilidad === true;
        const { data, error } = await actualizarProducto(id, {
            disponibilidad: nuevoEstado
        });
        if (error) return res.status(400).json({ error: error.message });
        if (!data) return res.status(404).json({ error: "Producto no encontrado" });
        return res.status(200).json({
            mensaje: "Disponibilidad actualizada correctamente",
            producto: data
        });
    } catch (error) {
        console.error("Error al actualizar disponibilidad:", error);
        return res.status(500).json({ error: "Error interno del servidor" });
    }
};
