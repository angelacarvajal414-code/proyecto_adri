// Fragmentos para pedidos-controller.js → cambiarEstado
//
// 1) En estadosValidos agrega:
//    "Cancelado",
//    "Cancelado por cocina"
//
// 2) Reemplaza el bloque de Cancelado por:

        const esCancelacion =
            estado === "Cancelado" ||
            estado === "Cancelado por cocina";

        if (esCancelacion) {
            // Cliente/mesero: Pendiente. Cocina: también Preparando.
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

// 3) Import en pedidos-controller.js:
// import {
//     crearDetallePedido,
//     obtenerDetallesPorPedido,
//     obtenerDetallesPedidoConProductos
// } from "../models/detalle-pedido-model.js";
