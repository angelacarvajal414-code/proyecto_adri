// ============================================================
// REEMPLAZAR la función `cambiarEstado` en pedidos-controller.js
// (conserva el resto del archivo y sus comentarios //)
// ============================================================

export const cambiarEstado = async (req, res) => {

    try {

        const { id } = req.params;

        const { estado } = req.body;


        // ======================================
        // ESTADOS PERMITIDOS
        // Flujo: Pendiente → Preparando → Listo → En camino → Entregado
        // Extra: Pendiente → Cancelado (mesero)
        // ======================================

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
            "Cancelado"
        ];


        // ======================================
        // VALIDAR ESTADO
        // ======================================

        if (!estadosValidos.includes(estado)) {
            return res.status(400).json({
                error:
                    "Estado no válido. El flujo es Pendiente → Preparando → Listo → En camino → Entregado (o Cancelado desde Pendiente)."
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

        // Cancelación solo desde Pendiente
        if (estado === "Cancelado") {
            if (pedidoActual.estado !== "Pendiente") {
                return res.status(409).json({
                    error:
                        `Solo se puede cancelar un pedido Pendiente (actual: ${pedidoActual.estado}).`
                });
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

            pedido:
                data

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
