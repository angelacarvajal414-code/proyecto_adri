import { supabase } from "../config/supabase.js";
import {
	obtenerProductoPorId,
	actualizarStock
} from "../models/producto-model.js";

const ESTADOS_CON_STOCK_DESCONTADO = new Set([
	"preparando",
	"en preparación",
	"en preparacion",
	"listo",
	"en camino",
	"entregado"
]);

function norm(e) {
	return String(e || "")
		.toLowerCase()
		.trim()
		.normalize("NFD")
		.replace(/[\u0300-\u036f]/g, "");
}

/** ¿Este estado ya implica que el stock se gastó? */
export function estadoYaDescontoStock(estado) {
	const e = norm(estado);
	if (e.includes("cancel")) return false;
	if (e.includes("prepar")) return true;
	if (e.includes("listo")) return true;
	if (e.includes("camino")) return true;
	if (e.includes("entreg")) return true;
	return ESTADOS_CON_STOCK_DESCONTADO.has(e);
}

/** Detalles del pedido con menu → producto_id y cantidad. */
export async function obtenerLineasStock(pedidoId) {
	const { data: detalles, error } = await supabase
		.from("detalle_pedido")
		.select("id, menu_id, cantidad")
		.eq("pedido_id", pedidoId);

	if (error) throw error;
	if (!detalles?.length) return [];

	const lineas = [];
	for (const d of detalles) {
		const { data: menu, error: errMenu } = await supabase
			.from("menu")
			.select("producto_id")
			.eq("id", d.menu_id)
			.maybeSingle();
		if (errMenu) throw errMenu;
		if (!menu?.producto_id) continue;
		lineas.push({
			producto_id: menu.producto_id,
			cantidad: Number(d.cantidad) || 0
		});
	}
	return lineas;
}

/** Resta stock de cada línea (no deja negativo). */
export async function descontarStockPedido(pedidoId) {
	const lineas = await obtenerLineasStock(pedidoId);
	for (const lin of lineas) {
		if (lin.cantidad <= 0) continue;
		const { data: prod, error } = await obtenerProductoPorId(lin.producto_id);
		if (error) throw error;
		if (!prod) continue;
		const actual = Number(prod.stock) || 0;
		const nuevo = Math.max(0, actual - lin.cantidad);
		const { error: errUp } = await actualizarStock(lin.producto_id, nuevo);
		if (errUp) throw errUp;
	}
	return lineas.length;
}

/** Suma de nuevo el stock (cancelación). */
export async function devolverStockPedido(pedidoId) {
	const lineas = await obtenerLineasStock(pedidoId);
	for (const lin of lineas) {
		if (lin.cantidad <= 0) continue;
		const { data: prod, error } = await obtenerProductoPorId(lin.producto_id);
		if (error) throw error;
		if (!prod) continue;
		const actual = Number(prod.stock) || 0;
		const nuevo = actual + lin.cantidad;
		const { error: errUp } = await actualizarStock(lin.producto_id, nuevo);
		if (errUp) throw errUp;
	}
	return lineas.length;
}
