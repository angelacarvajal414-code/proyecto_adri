import {
    crearAdicional,
    obtenerAdicionales,
    obtenerAdicionalPorId,
    actualizarAdicional,
    eliminarAdicional
} from "../models/adicional-model.js";


// ==========================================
// CREAR ADICIONAL
// ==========================================

export const crear = async (req, res) => {

    try {

        const {
            nombre,
            precio
        } = req.body;


        // ======================================
        // VALIDAR NOMBRE
        // ======================================

        if (
            !nombre ||
            nombre.trim() === ""
        ) {

            return res.status(400).json({
                error:
                    "El nombre del adicional es obligatorio"
            });

        }


        // ======================================
        // VALIDAR PRECIO
        // ======================================

        if (
            precio === undefined ||
            precio === null ||
            isNaN(Number(precio)) ||
            Number(precio) < 0
        ) {

            return res.status(400).json({
                error:
                    "El precio debe ser un número mayor o igual a 0"
            });

        }


        // ======================================
        // CREAR ADICIONAL
        // ======================================

        const {
            data,
            error
        } = await crearAdicional({

            nombre:
                nombre.trim(),

            precio:
                Number(precio)

        });


        if (error) {

            return res.status(400).json({
                error:
                    error.message
            });

        }


        return res.status(201).json({

            mensaje:
                "Adicional creado correctamente",

            adicional:
                data

        });


    } catch (error) {

        console.error(
            "Error al crear adicional:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// LISTAR TODOS LOS ADICIONALES
// ==========================================

export const listarAdicionales = async (req, res) => {

    try {

        const {
            data,
            error
        } = await obtenerAdicionales();


        if (error) {

            return res.status(500).json({
                error:
                    error.message
            });

        }


        return res.status(200).json({

            adicionales:
                data

        });


    } catch (error) {

        console.error(
            "Error al listar adicionales:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// OBTENER ADICIONAL POR ID
// ==========================================

export const obtener = async (req, res) => {

    try {

        const { id } = req.params;


        const {
            data,
            error
        } = await obtenerAdicionalPorId(id);


        if (error) {

            return res.status(500).json({
                error:
                    error.message
            });

        }


        if (!data) {

            return res.status(404).json({
                error:
                    "Adicional no encontrado"
            });

        }


        return res.status(200).json({

            adicional:
                data

        });


    } catch (error) {

        console.error(
            "Error al obtener adicional:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// ACTUALIZAR ADICIONAL
// ==========================================

export const editar = async (req, res) => {

    try {

        const { id } = req.params;

        const {
            nombre,
            precio
        } = req.body;


        // ======================================
        // CAMPOS A ACTUALIZAR
        // ======================================

        const camposActualizar = {};


        // ======================================
        // VALIDAR NOMBRE
        // ======================================

        if (nombre !== undefined) {

            if (
                !nombre ||
                nombre.trim() === ""
            ) {

                return res.status(400).json({
                    error:
                        "El nombre no puede estar vacío"
                });

            }

            camposActualizar.nombre =
                nombre.trim();

        }


        // ======================================
        // VALIDAR PRECIO
        // ======================================

        if (precio !== undefined) {

            if (
                precio === null ||
                isNaN(Number(precio)) ||
                Number(precio) < 0
            ) {

                return res.status(400).json({
                    error:
                        "El precio debe ser un número mayor o igual a 0"
                });

            }

            camposActualizar.precio =
                Number(precio);

        }


        // ======================================
        // VALIDAR CAMPOS
        // ======================================

        if (
            Object.keys(camposActualizar).length === 0
        ) {

            return res.status(400).json({
                error:
                    "Debes enviar al menos un campo para actualizar"
            });

        }


        // ======================================
        // ACTUALIZAR
        // ======================================

        const {
            data,
            error
        } = await actualizarAdicional(
            id,
            camposActualizar
        );


        if (error) {

            return res.status(400).json({
                error:
                    error.message
            });

        }


        if (!data) {

            return res.status(404).json({
                error:
                    "Adicional no encontrado"
            });

        }


        return res.status(200).json({

            mensaje:
                "Adicional actualizado correctamente",

            adicional:
                data

        });


    } catch (error) {

        console.error(
            "Error al actualizar adicional:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// ELIMINAR ADICIONAL
// ==========================================

export const eliminar = async (req, res) => {

    try {

        const { id } = req.params;


        const {
            data,
            error
        } = await eliminarAdicional(id);


        if (error) {

            return res.status(400).json({
                error:
                    error.message
            });

        }


        if (!data) {

            return res.status(404).json({
                error:
                    "Adicional no encontrado"
            });

        }


        return res.status(200).json({

            mensaje:
                "Adicional eliminado correctamente",

            adicional:
                data

        });


    } catch (error) {

        console.error(
            "Error al eliminar adicional:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};