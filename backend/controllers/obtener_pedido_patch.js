// Reemplazar SOLO export const obtenerPedido en pedidos-controller.js
// Asegura import de:
//   obtenerDetallesPedidoConProductos
// desde "../models/detalle-pedido-model.js"
// (además de obtenerDetallesPorPedido si se usa en otro lado)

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

            return res.status(500).json({
                error:
                    error.message
            });

        }


        if (!pedido) {

            return res.status(404).json({
                error:
                    "Pedido no encontrado"
            });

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
                error:
                    "No tienes permiso para consultar este pedido"
            });

        }


        if (
            !rolesAdministrativos.includes(usuario.rol) &&
            usuario.rol !== "cliente"
        ) {

            return res.status(403).json({
                error:
                    "No tienes permisos para consultar pedidos"
            });

        }


        // ======================================
        // OBTENER DETALLES CON PRODUCTOS
        // ======================================

        let detalles = [];
        const {
            data: detallesRich,
            error: errorDetalles
        } = await obtenerDetallesPedidoConProductos(id);

        if (errorDetalles) {
            // Fallback sin join
            const {
                data: detallesSimple,
                error: errorSimple
            } = await obtenerDetallesPorPedido(id);
            if (errorSimple) {
                return res.status(500).json({
                    error: errorSimple.message
                });
            }
            detalles = detallesSimple || [];
        } else {
            detalles = detallesRich || [];
        }


        // ======================================
        // AGREGAR ADICIONALES + NOMBRE PLATO
        // ======================================

        const detallesConAdicionales = [];


        for (const detalle of detalles) {

            const {
                data: adicionales,
                error: errorAdicionales
            } = await obtenerAdicionalesPorDetalle(
                detalle.id
            );


            if (errorAdicionales) {

                return res.status(500).json({
                    error:
                        errorAdicionales.message
                });

            }

            const menu = detalle.menu;
            const producto =
                (menu && menu.productos) ||
                detalle.productos ||
                detalle.producto ||
                null;

            const nombre =
                (producto && producto.nombre) ||
                detalle.nombre ||
                "Producto";

            detallesConAdicionales.push({

                ...detalle,

                nombre,

                producto_id:
                    (producto && producto.id_producto) ||
                    (menu && menu.producto_id) ||
                    detalle.producto_id ||
                    null,

                precio:
                    (producto && producto.precio) ||
                    detalle.precio ||
                    null,

                adicionales:
                    adicionales || []

            });

        }


        // ======================================
        // RESPUESTA
        // ======================================

        return res.status(200).json({

            pedido: {

                ...pedido,

                detalles:
                    detallesConAdicionales

            }

        });


    } catch (error) {

        console.error(
            "Error al obtener pedido:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};
