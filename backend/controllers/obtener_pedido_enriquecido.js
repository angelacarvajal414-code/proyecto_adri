// ============================================================
// PEGAR / REEMPLAZAR en pedidos-controller.js
//
// 1) Asegura estos imports (al inicio del archivo):
//
// import { supabase } from "../config/supabase.js";
// import {
//     crearDetallePedido,
//     obtenerDetallesPorPedido,
//     obtenerDetallesPedidoConProductos
// } from "../models/detalle-pedido-model.js";
// import { obtenerAdicionalesPorDetalle } from "../models/detalle-adicional-model.js";
//
// 2) Reemplaza TODA la función export const obtenerPedido por esta.
// ============================================================

/** Resuelve nombre, descripción e imagen a partir de menu_id. */
const resolverProductoPorMenuId = async (menuId) => {
    if (menuId === undefined || menuId === null) return null;

    const { data, error } = await supabase
        .from("menu")
        .select(`
            id,
            producto_id,
            productos (
                id_producto,
                nombre,
                descripcion,
                precio,
                imagen
            )
        `)
        .eq("id", Number(menuId))
        .maybeSingle();

    if (error || !data) return null;

    const prod = data.productos;
    if (!prod) return null;

    return {
        producto_id: prod.id_producto ?? data.producto_id,
        nombre: prod.nombre || null,
        descripcion: prod.descripcion || null,
        precio: prod.precio != null ? Number(prod.precio) : null,
        imagen: prod.imagen || null
    };
};

export const obtenerPedido = async (req, res) => {

    try {

        const { id } = req.params;
        const usuario = req.usuario;


        // ======================================
        // BUSCAR PEDIDO
        // ======================================

        const {
            data: pedido,
            error
        } = await obtenerPedidoPorId(id);


        if (error) {
            return res.status(500).json({ error: error.message });
        }

        if (!pedido) {
            return res.status(404).json({ error: "Pedido no encontrado" });
        }


        // ======================================
        // VERIFICAR PERMISOS
        // ======================================

        const rolesAdministrativos = [
            "administrador",
            "mesero",
            "cocina"
        ];

        if (
            usuario.rol === "cliente" &&
            pedido.cliente_id !== usuario.id
        ) {
            return res.status(403).json({
                error: "No tienes permiso para consultar este pedido"
            });
        }

        if (
            !rolesAdministrativos.includes(usuario.rol) &&
            usuario.rol !== "cliente"
        ) {
            return res.status(403).json({
                error: "No tienes permisos para consultar pedidos"
            });
        }


        // ======================================
        // DETALLES (simple + enriquecimiento)
        // ======================================

        const {
            data: detallesRaw,
            error: errorDetalles
        } = await obtenerDetallesPorPedido(id);

        if (errorDetalles) {
            return res.status(500).json({ error: errorDetalles.message });
        }

        const detallesConAdicionales = [];

        for (const detalle of (detallesRaw || [])) {

            const {
                data: adicionales,
                error: errorAdicionales
            } = await obtenerAdicionalesPorDetalle(detalle.id);

            if (errorAdicionales) {
                return res.status(500).json({
                    error: errorAdicionales.message
                });
            }

            // 1) Intento con join anidado (si existe la FK)
            let nombre = detalle.nombre || null;
            let descripcion = detalle.descripcion || null;
            let imagen = detalle.imagen || null;
            let precio = detalle.precio != null ? Number(detalle.precio) : null;
            let producto_id = detalle.producto_id || null;

            // 2) Resolución explícita por menu_id (fuente de verdad)
            const resuelto = await resolverProductoPorMenuId(detalle.menu_id);
            if (resuelto) {
                nombre = resuelto.nombre || nombre;
                descripcion = resuelto.descripcion || descripcion;
                imagen = resuelto.imagen || imagen;
                precio = resuelto.precio != null ? resuelto.precio : precio;
                producto_id = resuelto.producto_id || producto_id;
            }

            detallesConAdicionales.push({
                ...detalle,
                nombre: nombre || `Producto (menú #${detalle.menu_id})`,
                descripcion: descripcion || "",
                imagen: imagen || null,
                precio,
                producto_id,
                adicionales: adicionales || []
            });
        }


        // ======================================
        // RESPUESTA
        // ======================================

        return res.status(200).json({
            pedido: {
                ...pedido,
                detalles: detallesConAdicionales
            }
        });

    } catch (error) {

        console.error("Error al obtener pedido:", error);

        return res.status(500).json({
            error: "Error interno del servidor"
        });

    }

};
