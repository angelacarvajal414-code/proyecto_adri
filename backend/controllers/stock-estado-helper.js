import {
	descontarStockPedido,
	devolverStockPedido,
	estadoYaDescontoStock
} from "../services/stock-pedido.js";

export async function aplicarStockPorCambioEstado(
	pedidoId,
	anteriorEstado,
	nuevoEstado
) {
	const ant = String(anteriorEstado || "");
	const neu = String(nuevoEstado || "");
	const neuLow = neu.toLowerCase();

	if (!estadoYaDescontoStock(ant) && estadoYaDescontoStock(neu)) {
		await descontarStockPedido(pedidoId);
		return { accion: "descontado" };
	}

	if (
		estadoYaDescontoStock(ant) &&
		(neuLow.includes("cancel") || neuLow.includes("cancelado"))
	) {
		await devolverStockPedido(pedidoId);
		return { accion: "devuelto" };
	}

	return { accion: "ninguna" };
}
