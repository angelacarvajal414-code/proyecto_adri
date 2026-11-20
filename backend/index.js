import http from "http";
import express from "express";
import dotenv from "dotenv";
import cors from "cors";
import path from "path";
import { fileURLToPath } from "url";

import { conectaDB } from "./config/supabase.js";
import { attachSocket } from "./realtime/hub.js";

import usuariosRoutes from "./routers/usuarios.js";
import authRoutes from "./routers/auth.js";
import productoRoutes from "./routers/productos.js";
import pedidosRoutes from "./routers/pedidos.js";
import resenaRoutes from "./routers/resena.js";
import recuperarRouter from "./routers/recuperar.js";
import chatRouter from "./routers/chatRouters.js";
import mesasRoutes from "./routers/mesas.js";
import menuRoutes from "./routers/menu.js";
import categoriasRoutes from "./routers/categorias.js";
import adicionalesRoutes from "./routers/adicionales.js";
import ordersRoutes from "./routers/orders.js";

dotenv.config();
conectaDB();

// Necesario porque usamos ES Modules
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();

app.use(cors());
app.use(express.json());

// Servir archivos estáticos (importante para la política de privacidad)
app.use(express.static(path.join(__dirname, "public")));

// Rutas básicas
app.get("/health", (req, res) => res.status(200).send("ok"));

app.get("/", (req, res) => {
	res.json({
		mensaje: "bienvenido al backend de rincon de adri",
		estado: "en linea",
		version: "1.1.0",
		realtime: true
	});
});

// ========== RUTA DE POLÍTICA DE PRIVACIDAD ==========
app.get("/privacidad", (req, res) => {
	res.sendFile(path.join(__dirname, "public", "privacidad.html"));
});

// Rutas de la API
app.use("/api/usuarios", usuariosRoutes);
app.use("/api/productos", productoRoutes);
app.use("/api/pedidos", pedidosRoutes);
app.use("/api/resenas", resenaRoutes);
app.use("/api/recuperar", recuperarRouter);
app.use("/api/auth", authRoutes);
app.use("/api/chat", chatRouter);
app.use("/api/mesas", mesasRoutes);
app.use("/api/menu", menuRoutes);
app.use("/api/categorias", categoriasRoutes);
app.use("/api/adicionales", adicionalesRoutes);
app.use("/api/orders", ordersRoutes);

const PORT = process.env.PORT || 3000;
const server = http.createServer(app);

attachSocket(server)
	.then(() => {
		server.listen(PORT, () => {
			console.log(`Servidor + WebSocket en puerto ${PORT}`);
		});
	})
	.catch((err) => {
		console.error("Socket.IO no disponible, solo HTTP:", err.message);
		server.listen(PORT, () => {
			console.log(`Servidor HTTP en puerto ${PORT}`);
		});
	});