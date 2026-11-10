// Fragmento para cambiarEstado — reemplaza el bloque if (estado === "Cancelado")

        if (estado === "Cancelado") {
            // Mesero/cliente: Pendiente. Cocina puede denegar también en Preparando.
            const cancelable =
                pedidoActual.estado === "Pendiente" ||
                pedidoActual.estado === "Preparando";
            if (!cancelable) {
                return res.status(409).json({
                    error:
                        `Solo se puede cancelar desde Pendiente o Preparando (actual: ${pedidoActual.estado}).`
                });
            }
        } else if (siguienteEstado[pedidoActual.estado] !== estado) {
            return res.status(409).json({
                error:
                    `Transición no permitida: ${pedidoActual.estado} → ${estado}.`
            });
        }
