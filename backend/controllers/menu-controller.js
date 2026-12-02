import {
    crearMenu,
    obtenerMenus,
    obtenerMenuPorId,
    actualizarMenu,
    eliminarMenu,
    obtenerMenuDisponible
} from "../models/menu-model.js";
import { actualizarProducto } from "../models/producto-model.js";


// ==========================================
// CREAR ELEMENTO DEL MENÚ
// ==========================================

export const crear = async (req, res) => {

    try {

        const {
            producto_id,
            categoria_id,
            disponible
        } = req.body;


        // ======================================
        // VALIDAR PRODUCTO
        // ======================================

        if (!producto_id) {

            return res.status(400).json({
                error: "El producto_id es obligatorio"
            });

        }


        // ======================================
        // VERIFICAR QUE EL PRODUCTO EXISTA
        // ======================================

        const {
            data: producto,
            error: errorProducto
        } = await import("../config/supabase.js")
            .then(({ supabase }) =>
                supabase
                    .from("productos")
                    .select("id_producto, nombre, es_insumo")
                    .eq("id_producto", producto_id)
                    .maybeSingle()
            );


        if (errorProducto) {

            return res.status(500).json({
                error: errorProducto.message
            });

        }


        if (!producto) {

            return res.status(404).json({
                error: "El producto indicado no existe"
            });

        }

        if (producto.es_insumo === true) {
            return res.status(400).json({
                error: "Los insumos no se pueden agregar al menú de venta"
            });
        }


        // ======================================
        // CREAR MENÚ
        // ======================================

        const {
            data,
            error
        } = await crearMenu({

            producto_id: Number(producto_id),

            categoria_id:
                categoria_id
                    ? Number(categoria_id)
                    : null,

            disponible:
                disponible !== undefined
                    ? disponible
                    : true

        });


        if (error) {

            return res.status(400).json({
                error: error.message
            });

        }


        return res.status(201).json({

            mensaje:
                "Elemento agregado al menú correctamente",

            menu: data

        });


    } catch (error) {

        console.error(
            "Error al crear elemento del menú:",
            error
        );

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};


// ==========================================
// LISTAR TODO EL MENÚ
// ==========================================

export const listarMenus = async (req, res) => {

    try {

        const {
            data,
            error
        } = await obtenerMenus();


        if (error) {

            return res.status(500).json({
                error: error.message
            });

        }


        return res.status(200).json({
            menu: data
        });


    } catch (error) {

        console.error(
            "Error al listar el menú:",
            error
        );

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};


// ==========================================
// OBTENER MENÚ POR ID
// ==========================================

export const obtener = async (req, res) => {

    try {

        const { id } = req.params;


        const {
            data,
            error
        } = await obtenerMenuPorId(id);


        if (error) {

            return res.status(500).json({
                error: error.message
            });

        }


        if (!data) {

            return res.status(404).json({
                error: "Elemento del menú no encontrado"
            });

        }


        return res.status(200).json({
            menu: data
        });


    } catch (error) {

        console.error(
            "Error al obtener elemento del menú:",
            error
        );

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};


// ==========================================
// ACTUALIZAR ELEMENTO DEL MENÚ
// ==========================================

export const editar = async (req, res) => {

    try {

        const { id } = req.params;

        const {
            producto_id,
            categoria_id,
            disponible
        } = req.body;

        if (disponible !== undefined && typeof disponible !== "boolean") {
            return res.status(400).json({
                error: "disponible debe ser un valor booleano"
            });
        }

        let productoIdActualizado;
        let disponibilidadAnterior;
        if (disponible !== undefined) {
            const {
                data: menuActual,
                error: errorMenuActual
            } = await obtenerMenuPorId(id);

            if (errorMenuActual) {
                return res.status(500).json({ error: errorMenuActual.message });
            }
            if (!menuActual) {
                return res.status(404).json({
                    error: "Elemento del menú no encontrado"
                });
            }

            productoIdActualizado = menuActual.producto_id;
            const producto = Array.isArray(menuActual.productos)
                ? menuActual.productos[0]
                : menuActual.productos;
            disponibilidadAnterior = producto?.disponibilidad;
            if (productoIdActualizado == null || typeof disponibilidadAnterior !== "boolean") {
                return res.status(500).json({
                    error: "No se pudo determinar la disponibilidad actual del producto"
                });
            }

            const {
                data: productoActualizado,
                error: errorProducto
            } = await actualizarProducto(productoIdActualizado, {
                disponibilidad: disponible
            });
            if (errorProducto) {
                return res.status(400).json({ error: errorProducto.message });
            }
            if (!productoActualizado) {
                return res.status(404).json({ error: "Producto no encontrado" });
            }
        }


        // ======================================
        // CONSTRUIR CAMPOS A ACTUALIZAR
        // ======================================

        const camposActualizar = {};


        if (producto_id !== undefined) {

            camposActualizar.producto_id =
                Number(producto_id);

        }


        if (categoria_id !== undefined) {

            camposActualizar.categoria_id =
                categoria_id === null
                    ? null
                    : Number(categoria_id);

        }


        if (disponible !== undefined) {
            camposActualizar.disponible =
                disponible;

        }


        // ======================================
        // VALIDAR QUE HAYA CAMPOS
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
        } = await actualizarMenu(
            id,
            camposActualizar
        );

        if (error || !data) {
            let errorReversion;
            if (productoIdActualizado != null) {
                const resultadoReversion = await actualizarProducto(
                    productoIdActualizado,
                    { disponibilidad: disponibilidadAnterior }
                );
                errorReversion = resultadoReversion.error;
            }

            if (errorReversion) {
                console.error("No se pudo revertir la disponibilidad del producto:", {
                    productoId: productoIdActualizado,
                    message: errorReversion.message
                });
                return res.status(500).json({
                    error: `No se pudo actualizar el menú ni revertir la disponibilidad: ${error?.message || "elemento no encontrado"}`
                });
            }
        }

        if (error) {

            return res.status(400).json({
                error: error.message
            });

        }


        if (!data) {

            return res.status(404).json({
                error: "Elemento del menú no encontrado"
            });

        }


        return res.status(200).json({

            mensaje:
                "Elemento del menú actualizado correctamente",

            menu: data

        });


    } catch (error) {

        console.error(
            "Error al actualizar elemento del menú:",
            error
        );

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};


// ==========================================
// ELIMINAR ELEMENTO DEL MENÚ
// ==========================================

export const eliminar = async (req, res) => {

    try {

        const { id } = req.params;


        const {
            data,
            error
        } = await eliminarMenu(id);


        if (error) {
            if (error.code === "23503") {
                const {
                    data: menuDesactivado,
                    error: errorDesactivacion
                } = await actualizarMenu(id, { disponible: false });

                if (errorDesactivacion) {
                    return res.status(400).json({
                        error: errorDesactivacion.message
                    });
                }

                if (!menuDesactivado) {
                    return res.status(404).json({
                        error: "Elemento del menú no encontrado"
                    });
                }

                return res.status(200).json({
                    mensaje:
                        "El producto tiene pedidos anteriores. Se quitó del menú y se conservaron esos pedidos.",
                    menu: menuDesactivado
                });
            }

            return res.status(400).json({
                error: error.message
            });

        }


        if (!data) {

            return res.status(404).json({
                error: "Elemento del menú no encontrado"
            });

        }


        return res.status(200).json({

            mensaje:
                "Elemento eliminado del menú correctamente",

            menu: data

        });


    } catch (error) {

        console.error(
            "Error al eliminar elemento del menú:",
            error
        );

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};


// ==========================================
// OBTENER MENÚ DISPONIBLE
// ==========================================

export const listarDisponibles = async (req, res) => {

    try {

        const {
            data,
            error
        } = await obtenerMenuDisponible();


        if (error) {

            return res.status(500).json({
                error: error.message
            });

        }


        return res.status(200).json({
            menu: data
        });


    } catch (error) {

        console.error(
            "Error al obtener menú disponible:",
            error
        );

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};