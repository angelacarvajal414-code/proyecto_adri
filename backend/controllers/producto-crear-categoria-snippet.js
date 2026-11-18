import {
    crearProducto,
    obtenerProductos,
    obtenerProductosInventario,
    obtenerProductoPorId,
    actualizarProducto,
    actualizarStock as actualizarStockModel,
    obtenerProductosDisponibles as obtenerProductosDisponiblesModel
} from "../models/producto-model.js";

export const crear = async (req, res) => {
    try {
        const {
            nombre,
            descripcion,
            precio,
            stock,
            stock_minimo,
            disponibilidad,
            categoria_id
        } = req.body;

        const imagen_url = req.file ? req.file.path : null;

        if (!nombre || precio === undefined) {
            return res.status(400).json({
                error: "Nombre y precio son obligatorios"
            });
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
                : true
        };

        if (categoria_id !== undefined && categoria_id !== null && categoria_id !== "") {
            const cid = Number(categoria_id);
            if (Number.isFinite(cid) && cid > 0) {
                payload.categoria_id = cid;
            }
        }

        const { data, error } = await crearProducto(payload);

        if (error) {
            return res.status(400).json({ error: error.message });
        }

        return res.status(201).json({
            mensaje: "Producto creado correctamente",
            producto: data ? data[0] : null
        });
    } catch (error) {
        console.error("Error al crear producto:", error);
        return res.status(500).json({ error: "Error interno del servidor" });
    }
};
