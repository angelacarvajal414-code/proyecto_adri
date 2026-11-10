// Reemplaza SOLO export const cambiarEstado en pedidos-controller.js

export const cambiarEstado = async (req, res) => {

    try {

        const { id } = req.params;

        const { estado } = req.body;

        const rol = String(req.usuario?.rol ?? "")
            .toLowerCase()
            .trim();
        const esCliente = rol === "cliente";
        const esCocina = rol === "cocina";


        // ======================================
        // ESTADOS PERMITIDOS
        // ======================================
        // Flujo: Pendiente → Preparando → Listo → En camino → Entregado
        // Cancelado: desde Pendiente (cliente/mesero/admin)
        // Cancelado por cocina: desde Pendiente o Preparando

        const siguienteEstado = {
            "Pendiente": "Preparando",
            "Preparando": "Listo",
            "Listo": "En camino",
            "En camino": "Entregado"
        };

        const estadosValidos = [
            "Preparando",
            "Listo",
            "En camino",
            "Entregado",
            "Cancelado",
            "Cancelado por cocina"
        ];


        // ======================================
        // VALIDAR ESTADO
        // ======================================

        if (!estadosValidos.includes(estado)) {

            return res.status(400).json({
                error:
                    "Estado no válido. Flujo: Pendiente → Preparando → Listo → En camino → Entregado. Cancelación: Cancelado o Cancelado por cocina."
            });

        }

        const esCancelacion =
            estado === "Cancelado" ||
            estado === "Cancelado por cocina";

        // Cliente solo puede Cancelado (no "por cocina")
        if (esCliente && estado !== "Cancelado") {
            return res.status(403).json({
                error:
                    "El cliente solo puede cancelar un pedido pendiente."
            });
        }

        const {
            data: pedidoActual,
            error: errorPedido
        } = await obtenerPedidoPorId(id);

        if (errorPedido) {
            return res.status(500).json({
                error:
                    errorPedido.message
            });
        }

        if (!pedidoActual) {
            return res.status(404).json({
                error:
                    "Pedido no encontrado"
            });
        }

        // Cliente: solo su propio pedido
        if (esCliente) {
            const uid = String(req.usuario?.id ?? "");
            const pid = String(
                pedidoActual.cliente_id ??
                pedidoActual.usuario_id ??
                pedidoActual.id_usuario ??
                ""
            );
            if (!uid || uid !== pid) {
                return res.status(403).json({
                    error:
                        "Solo puedes cancelar tus propios pedidos."
                });
            }
        }

        if (esCancelacion) {
            // Pendiente: cualquiera autorizado
            // Preparando: cocina (denegar) o admin/mesero
            const actual = pedidoActual.estado;
            const ok =
                actual === "Pendiente" ||
                actual === "Preparando";
            if (!ok) {
                return res.status(409).json({
                    error:
                        `Solo se puede cancelar desde Pendiente o Preparando (actual: ${actual}).`
                });
            }
            // "Cancelado por cocina" preferible desde cocina en Preparando
            if (
                estado === "Cancelado por cocina" &&
                !esCocina &&
                rol !== "administrador"
            ) {
                // mesero puede usar Cancelado; si envía por cocina, también se permite
            }
        } else if (siguienteEstado[pedidoActual.estado] !== estado) {
            return res.status(409).json({
                error:
                    `Transición no permitida: ${pedidoActual.estado} → ${estado}.`
            });
        }


        // ======================================
        // ACTUALIZAR ESTADO
        // ======================================

        const {
            data,
            error
        } = await actualizarEstadoPedido(
            id,
            estado,
            pedidoActual.estado
        );


        if (error) {

            return res.status(400).json({
                error:
                    error.message
            });

        }


        if (!data) {

            return res.status(409).json({
                error:
                    "El estado del pedido cambió. Actualiza la pantalla e inténtalo de nuevo."
            });

        }


        return res.status(200).json({

            mensaje:
                "Estado del pedido actualizado correctamente",

            pedido: data

        });


    } catch (error) {

        console.error(
            "Error al cambiar estado:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};
