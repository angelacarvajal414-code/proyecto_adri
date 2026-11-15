/**
 * Hub Socket.IO compartido.
 * Eventos:
 *  - pedido:creado   { pedido }
 *  - pedido:estado   { id, estado, pedido? }
 *  - mesa:estado     { id, estado, mesa? }
 */

let io = null;

export function attachSocket(server) {
	// import dinámico para no romper si aún no instalaron socket.io
	return import("socket.io").then(({ Server }) => {
		io = new Server(server, {
			cors: { origin: "*", methods: ["GET", "POST", "PUT", "DELETE"] },
			path: "/socket.io"
		});

		io.on("connection", (socket) => {
			console.log("[socket] conectado:", socket.id);
			socket.on("join", (room) => {
				if (typeof room === "string" && room.length < 64) {
					socket.join(room);
				}
			});
			socket.on("disconnect", () => {
				console.log("[socket] desconectado:", socket.id);
			});
		});

		console.log("[socket] Socket.IO listo en /socket.io");
		return io;
	});
}

export function emitPedidoCreado(pedido) {
	if (!io) return;
	io.emit("pedido:creado", { pedido });
}

export function emitPedidoEstado(payload) {
	if (!io) return;
	io.emit("pedido:estado", payload);
}

export function emitMesaEstado(payload) {
	if (!io) return;
	io.emit("mesa:estado", payload);
}
