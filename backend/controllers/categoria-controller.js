import {
    crearCategoria,
    obtenerCategorias,
    obtenerCategoriaPorId,
    actualizarCategoria,
    eliminarCategoria
} from "../models/categoria-model.js";

// Tipos:
// - productos  → platos/bebidas (menú y gestión de productos)
// - adicionales → extras al pedir un producto
// - insumos    → inventario de insumos (solo admin)
const tiposValidos = ["productos", "adicionales", "insumos"];

const normalizarTipo = (tipo) => {
    const t = String(tipo ?? "productos").toLowerCase().trim();
    if (
        t === "insumos" ||
        t === "insumo" ||
        t === "inventario" ||
        t.includes("invent")
    ) {
        return "insumos";
    }
    if (
        t === "adicional" ||
        t === "adicionales" ||
        t === "extra" ||
        t === "extras"
    ) {
        return "adicionales";
    }
    if (
        t === "producto" ||
        t === "productos" ||
        t === "plato" ||
        t === "platos" ||
        t === "menu" ||
        t === "menú"
    ) {
        return "productos";
    }
    return t;
};


// ==========================================
// CREAR CATEGORÍA
// ==========================================

export const crear = async (req, res) => {

    try {

        const { nombre, tipo } = req.body;


        // ======================================
        // VALIDAR NOMBRE
        // ======================================

        if (!nombre || nombre.trim() === "") {

            return res.status(400).json({
                error: "El nombre de la categoría es obligatorio"
            });

        }

        const tipoNorm = normalizarTipo(tipo);
        if (!tiposValidos.includes(tipoNorm)) {
            return res.status(400).json({
                error:
                    "El tipo debe ser \"productos\", \"adicionales\" o \"insumos\""
            });
        }


        // ======================================
        // CREAR CATEGORÍA
        // ======================================

        const {
            data,
            error
        } = await crearCategoria({
            nombre: nombre.trim(),
            tipo: tipoNorm
        });


        if (error) {

            return res.status(400).json({
                error: error.message
            });

        }


        return res.status(201).json({

            mensaje:
                "Categoría creada correctamente",

            categoria: data

        });


    } catch (error) {

        console.error(
            "Error al crear categoría:",
            error
        );

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};


// ==========================================
// LISTAR TODAS LAS CATEGORÍAS
// ==========================================

export const listarCategorias = async (req, res) => {

    try {

        const {
            data,
            error
        } = await obtenerCategorias();


        if (error) {

            return res.status(500).json({
                error: error.message
            });

        }


        return res.status(200).json({
            categorias: data
        });


    } catch (error) {

        console.error(
            "Error al listar categorías:",
            error
        );

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};


// ==========================================
// OBTENER CATEGORÍA POR ID
// ==========================================

export const obtener = async (req, res) => {

    try {

        const { id } = req.params;


        const {
            data,
            error
        } = await obtenerCategoriaPorId(id);


        if (error) {

            return res.status(500).json({
                error: error.message
            });

        }


        if (!data) {

            return res.status(404).json({
                error: "Categoría no encontrada"
            });

        }


        return res.status(200).json({
            categoria: data
        });


    } catch (error) {

        console.error(
            "Error al obtener categoría:",
            error
        );

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};


// ==========================================
// ACTUALIZAR CATEGORÍA
// ==========================================

export const editar = async (req, res) => {

    try {

        const { id } = req.params;

        const { nombre, tipo } = req.body;

        const campos = {};


        // ======================================
        // VALIDAR NOMBRE
        // ======================================

        if (nombre !== undefined) {
            if (String(nombre).trim() === "") {
                return res.status(400).json({
                    error: "El nombre de la categoría es obligatorio"
                });
            }
            campos.nombre = String(nombre).trim();
        }

        if (tipo !== undefined) {
            const tipoNorm = normalizarTipo(tipo);
            if (!tiposValidos.includes(tipoNorm)) {
                return res.status(400).json({
                    error:
                        "El tipo debe ser \"productos\", \"adicionales\" o \"insumos\""
                });
            }
            campos.tipo = tipoNorm;
        }

        if (Object.keys(campos).length === 0) {
            return res.status(400).json({
                error: "Debes enviar nombre y/o tipo para actualizar"
            });
        }


        // ======================================
        // ACTUALIZAR
        // ======================================

        const {
            data,
            error
        } = await actualizarCategoria(
            id,
            campos
        );


        if (error) {

            return res.status(400).json({
                error: error.message
            });

        }


        if (!data) {

            return res.status(404).json({
                error: "Categoría no encontrada"
            });

        }


        return res.status(200).json({

            mensaje:
                "Categoría actualizada correctamente",

            categoria: data

        });


    } catch (error) {

        console.error(
            "Error al actualizar categoría:",
            error
        );

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};


// ==========================================
// ELIMINAR CATEGORÍA
// ==========================================

export const eliminar = async (req, res) => {

    try {

        const { id } = req.params;
        const categoriaId = Number(id);

        if (!Number.isSafeInteger(categoriaId) || categoriaId <= 0) {
            return res.status(400).json({
                error: "El ID de la categoría no es válido"
            });
        }

        const {
            data,
            error
        } = await eliminarCategoria(categoriaId);


        if (error) {
            if (error.code === "23503") {
                return res.status(409).json({
                    error: "No se puede eliminar esta categoría porque tiene productos, adicionales o elementos del menú asociados. Elimina o reasigna esos elementos primero.",
                    details: error.details || error.message,
                    code: error.code
                });
            }

            return res.status(500).json({
                error: error.message || "No se pudo eliminar la categoría",
                details: error.details,
                code: error.code
            });

        }


        if (!data) {

            return res.status(404).json({
                error: "Categoría no encontrada"
            });

        }


        return res.status(200).json({

            mensaje:
                "Categoría eliminada correctamente",

            categoria: data

        });

    } catch (error) {

        console.error(
            "Error al eliminar categoría:",
            error
        );

        return res.status(500).json({
            error: error.message || "Error interno al eliminar la categoría"
        });

    }

};
