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
            precio,
            descripcion,
            stock,
            categoria_id
        } = req.body;
        const imagen_url = req.file ? req.file.path : null;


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

        const payload = {
            nombre: nombre.trim(),
            precio: Number(precio),
            descripcion: descripcion?.trim() || null,
            stock: stock !== undefined && Number.isFinite(Number(stock)) && Number(stock) >= 0
                ? Number(stock)
                : 0,
            imagen: imagen_url
        };
        if (categoria_id !== undefined && categoria_id !== null && categoria_id !== "") {
            const categoriaId = Number(categoria_id);
            if (!Number.isFinite(categoriaId) || categoriaId <= 0) {
                return res.status(400).json({ error: "La categoría no es válida" });
            }
            payload.categoria_id = categoriaId;
        }

        const {
            data,
            error
        } = await crearAdicional(payload);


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
            precio,
            descripcion,
            stock,
            categoria_id
        } = req.body;


        // ======================================
        // CAMPOS A ACTUALIZAR
        // ======================================

        const camposActualizar = {};
        if (req.file) camposActualizar.imagen = req.file.path;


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

        if (descripcion !== undefined) {
            camposActualizar.descripcion = descripcion.trim();
        }

        if (stock !== undefined) {
            if (!Number.isFinite(Number(stock)) || Number(stock) < 0) {
                return res.status(400).json({
                    error: "El stock debe ser un número mayor o igual a 0"
                });
            }
            camposActualizar.stock = Number(stock);
        }

        if (categoria_id !== undefined) {
            const categoriaId = Number(categoria_id);
            if (!Number.isFinite(categoriaId) || categoriaId <= 0) {
                return res.status(400).json({ error: "La categoría no es válida" });
            }
            camposActualizar.categoria_id = categoriaId;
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