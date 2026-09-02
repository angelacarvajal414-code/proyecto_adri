import express from "express";
import dotenv from "dotenv";
import { conectaDB, supabase } from "./config/supabase.js";
import usuariosRoutes from "./routers/usuarios.js";
import productoRoutes from './routers/productos.js';
import pedidosRoutes from "./routers/pedidos.js";
import resenaRoutes from "./routers/resena.js";
import chatbotRoutes from "./routers/chatbot.js";
import recuperarRouter from "./routers/recuperar.js";
import cors from "cors";

//cargamos las variables
dotenv.config();
conectaDB();

//creamos la aplicacion de express
const app = express();

//leer el cors
app.use(cors());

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
app.use("/api/chatbot",chatbotRoutes);
app.use("/api/recuperar", recuperarRouter);



//configuramos el puerto 
const PORT = 3000;
//poner a escuchar el servidor
app.listen(PORT, () => {
    console.log(`servidor escuchando el puerto ${PORT}`);
    console.log(`http://localhost:${PORT}`);
});