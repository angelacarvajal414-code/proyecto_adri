import {crearResena, obtenerResenas, obtenerResenaPorId, obtenerResenasPorProducto, obtenerResenasPorUsuario, actualizarResena, eliminarResena} from "../models/resena-model.js";
import {obtenerProductoPorId} from "../models/producto-model.js";


// ==========================================
// CREAR RESEÑA
// ==========================================

export const crear = async (req, res) => {

    try {

        // El usuario sale del JWT
        const id_usuario =
            req.usuario.id_usuario;


        const {
            id_producto,
            calificacion,
            comentario
        } = req.body;


        // ======================================
        // VALIDAR PRODUCTO
        // ======================================

        if (!id_producto) {

            return res.status(400).json({
                error:
                    "El producto es obligatorio"
            });

        }


        // ======================================
        // VALIDAR CALIFICACIÓN
        // ======================================

        if (
            calificacion === undefined ||
            !Number.isInteger(Number(calificacion)) ||
            Number(calificacion) < 1 ||
            Number(calificacion) > 5
        ) {

            return res.status(400).json({
                error:
                    "La calificación debe ser un número entero entre 1 y 5"
            });

        }

        // ======================================
        // VALIDAR COMENTARIO
        // ======================================

        if (
            comentario !== undefined &&
            comentario !== null &&
            typeof comentario !== "string"
        ) {

            return res.status(400).json({
                error:
                    "El comentario debe ser texto"
            });

        }


        // ======================================
        // VERIFICAR PRODUCTO
        // ======================================

        const {
            data: producto,
            error: errorProducto
        } = await obtenerProductoPorId(
            id_producto
        );


        if (errorProducto) {

            return res.status(500).json({
                error:
                    errorProducto.message
            });

        }


        if (!producto) {

            return res.status(404).json({
                error:
                    "El producto no existe"
            });

        }


        // ======================================
        // CREAR RESEÑA
        // ======================================

        const {
            data,
            error
        } = await crearResena({

            id_usuario,

            id_producto,

            calificacion:
                Number(calificacion),

            comentario:
                comentario || null

        });


        if (error) {

            return res.status(400).json({
                error:
                    error.message
            });

        }


        // ======================================
        // RESPUESTA
        // ======================================

        return res.status(201).json({

            mensaje:
                "Reseña creada correctamente",

            resena:
                data

        });


    } catch (error) {

        console.error(
            "Error al crear reseña:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// LISTAR TODAS LAS RESEÑAS
// ==========================================

export const listarResenas = async (req, res) => {

    try {

        const {
            data,
            error
        } = await obtenerResenas();


        if (error) {

            return res.status(500).json({
                error:
                    error.message
            });

        }


        return res.status(200).json({

            resenas:
                data

        });


    } catch (error) {

        console.error(
            "Error al listar reseñas:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// OBTENER RESEÑA POR ID
// ==========================================

export const obtenerPorId = async (req, res) => {

    try {

        const { id } = req.params;


        const {
            data,
            error
        } = await obtenerResenaPorId(id);


        if (error) {

            return res.status(500).json({
                error:
                    error.message
            });

        }


        if (!data) {

            return res.status(404).json({
                error:
                    "Reseña no encontrada"
            });

        }


        return res.status(200).json({

            resena:
                data

        });


    } catch (error) {

        console.error(
            "Error al obtener reseña:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// LISTAR RESEÑAS DE UN PRODUCTO
// ==========================================

export const listarPorProducto = async (req, res) => {

    try {

        const {
            id_producto
        } = req.params;


        const {
            data: producto,
            error: errorProducto
        } = await obtenerProductoPorId(
            id_producto
        );


        if (errorProducto) {

            return res.status(500).json({
                error:
                    errorProducto.message
            });

        }


        if (!producto) {

            return res.status(404).json({
                error:
                    "El producto no existe"
            });

        }


        const {
            data,
            error
        } = await obtenerResenasPorProducto(
            id_producto
        );


        if (error) {

            return res.status(500).json({
                error:
                    error.message
            });

        }


        return res.status(200).json({

            producto: {

                id_producto:
                    producto.id_producto,

                nombre:
                    producto.nombre

            },

            resenas:
                data

        });


    } catch (error) {

        console.error(
            "Error al obtener reseñas del producto:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// MIS RESEÑAS
// ==========================================

export const misResenas = async (req, res) => {

    try {

        const id_usuario =
            req.usuario.id_usuario;


        const {
            data,
            error
        } = await obtenerResenasPorUsuario(
            id_usuario
        );


        if (error) {

            return res.status(500).json({
                error:
                    error.message
            });

        }


        return res.status(200).json({

            resenas:
                data

        });


    } catch (error) {

        console.error(
            "Error al obtener mis reseñas:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// ACTUALIZAR RESEÑA
// ==========================================

export const actualizar = async (req, res) => {

    try {

        const { id } = req.params;

        const id_usuario =
            req.usuario.id_usuario;


        const {
            calificacion,
            comentario
        } = req.body;


        // ======================================
        // BUSCAR RESEÑA
        // ======================================

        const {
            data: resena,
            error: errorBusqueda
        } = await obtenerResenaPorId(id);


        if (errorBusqueda) {

            return res.status(500).json({
                error:
                    errorBusqueda.message
            });

        }


        if (!resena) {

            return res.status(404).json({
                error:
                    "Reseña no encontrada"
            });

        }


        // ======================================
        // VERIFICAR PROPIETARIO
        // ======================================

        if (
            resena.id_usuario !== id_usuario
        ) {

            return res.status(403).json({
                error:
                    "No tienes permiso para modificar esta reseña"
            });

        }


        // ======================================
        // VALIDAR CALIFICACIÓN
        // ======================================

        if (
            calificacion !== undefined &&
            (
                !Number.isInteger(
                    Number(calificacion)
                ) ||
                Number(calificacion) < 1 ||
                Number(calificacion) > 5
            )
        ) {

            return res.status(400).json({
                error:
                    "La calificación debe ser un número entero entre 1 y 5"
            });

        }

        // ======================================
        // VALIDAR COMENTARIO
        // ======================================

        if (
            comentario !== undefined &&
            comentario !== null &&
            typeof comentario !== "string"
        ) {

            return res.status(400).json({
                error:
                    "El comentario debe ser texto"
            });

        }


        // ======================================
        // PREPARAR CAMPOS
        // ======================================

        const camposActualizar = {};


        if (calificacion !== undefined) {

            camposActualizar.calificacion =
                Number(calificacion);

        }


        if (comentario !== undefined) {

            camposActualizar.comentario =
                comentario;

        }


        // Evitar actualización vacía
        if (
            Object.keys(camposActualizar).length === 0
        ) {

            return res.status(400).json({
                error:
                    "No hay datos para actualizar"
            });

        }


        // ======================================
        // ACTUALIZAR
        // ======================================

        const {
            data,
            error
        } = await actualizarResena(
            id,
            camposActualizar
        );


        if (error) {

            return res.status(400).json({
                error:
                    error.message
            });

        }


        return res.status(200).json({

            mensaje:
                "Reseña actualizada correctamente",

            resena:
                data

        });


    } catch (error) {

        console.error(
            "Error al actualizar reseña:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// ELIMINAR RESEÑA
// ==========================================

export const eliminar = async (req, res) => {

    try {

        const { id } = req.params;

        const id_usuario =
            req.usuario.id_usuario;


        // ======================================
        // BUSCAR RESEÑA
        // ======================================

        const {
            data: resena,
            error: errorBusqueda
        } = await obtenerResenaPorId(id);


        if (errorBusqueda) {

            return res.status(500).json({
                error:
                    errorBusqueda.message
            });

        }


        if (!resena) {

            return res.status(404).json({
                error:
                    "Reseña no encontrada"
            });

        }


        // ======================================
        // VERIFICAR PROPIETARIO
        // ======================================

        if (
            resena.id_usuario !== id_usuario
        ) {

            return res.status(403).json({
                error:
                    "No tienes permiso para eliminar esta reseña"
            });

        }


        // ======================================
        // ELIMINAR
        // ======================================

        const {
            data,
            error
        } = await eliminarResena(id);


        if (error) {

            return res.status(400).json({
                error:
                    error.message
            });

        }


        return res.status(200).json({

            mensaje:
                "Reseña eliminada correctamente",

            resena:
                data

        });


    } catch (error) {

        console.error(
            "Error al eliminar reseña:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};