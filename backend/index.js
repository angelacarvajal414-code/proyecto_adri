import express from "express";
import dotenv from "dotenv";
import { conectaDB, supabase } from "./config/supabase.js";
import usuariosRoutes from "./routers/usuarios.js";
import authRoutes from "./routers/auth.js";
import productoRoutes from './routers/productos.js';
import pedidosRoutes from "./routers/pedidos.js";
import resenaRoutes from "./routers/resena.js";
import recuperarRouter from "./routers/recuperar.js";
import chatRouter from "./routers/chatRouters.js";
import mesasRoutes from "./routers/mesas.js";
import menuRoutes from "./routers/menu.js";
import categoriasRoutes from "./routers/categorias.js";
import adicionalesRoutes from "./routers/adicionales.js";
import ordersRoutes from "./routers/orders.js";
import cors from "cors";

//cargamos las variables
dotenv.config();
conectaDB();

//creamos la aplicacion de express
const app = express();

//leer el cors
app.use(cors());

app.get("/health", (req, res) => {
    res.status(200).send("ok");
});

//leer el json
app.use(express.json());    

//creamos la ruta
app.get("/", (req, res) => {
    res.json({
        mensaje:"bienvenido al backend de rincon de adri ",
        estado:"en linea.",
        vercion:"1.0.0",
    });
});

//rutas de autentificacion
app.use("/api/usuarios", usuariosRoutes);
app.use('/api/productos', productoRoutes);
app.use("/api/pedidos", pedidosRoutes);
app.use("/api/resenas", resenaRoutes);
app.use("/api/recuperar", recuperarRouter);
app.use("/api/auth", authRoutes);
app.use("/api/chat", chatRouter);
app.use("/api/mesas",mesasRoutes);
app.use("/api/menu", menuRoutes);
app.use("/api/categorias", categoriasRoutes);
app.use("/api/adicionales", adicionalesRoutes);
app.use("/api/orders", ordersRoutes);



// Configuramos el puerto y ponemos a escuchar el servidor
const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
    console.log(`Servidor corriendo en http://localhost:${PORT}`);
    console.log(`http://localhost:${PORT}`);
});