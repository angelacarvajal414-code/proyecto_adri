import {
    crearCategoria,
    obtenerCategorias,
    obtenerCategoriaPorId,
    actualizarCategoria,
    eliminarCategoria
} from "../models/categoria-model.js";


// ==========================================
// CREAR CATEGORÍA
// ==========================================

export const crear = async (req, res) => {

    try {

        const { nombre } = req.body;


        // ======================================
        // VALIDAR NOMBRE
        // ======================================

        if (!nombre || nombre.trim() === "") {

            return res.status(400).json({
                error: "El nombre de la categoría es obligatorio"
            });

        }


        // ======================================
        // CREAR CATEGORÍA
        // ======================================

        const {
            data,
            error
        } = await crearCategoria({
            nombre: nombre.trim()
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

        const { nombre } = req.body;


        // ======================================
        // VALIDAR NOMBRE
        // ======================================

        if (
            nombre === undefined ||
            nombre.trim() === ""
        ) {

            return res.status(400).json({
                error:
                    "El nombre de la categoría es obligatorio"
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
            {
                nombre: nombre.trim()
            }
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


        const {
            data,
            error
        } = await eliminarCategoria(id);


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
                "Categoría eliminada correctamente",

            categoria: data

        });

    } catch (error) {

        console.error(
            "Error al eliminar categoría:",
            error
        );

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};