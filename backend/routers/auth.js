import express from "express";
import {
    registro,
    login,
    verificarCuenta
} from "../controllers/auth-controller.js";

import {
    verificarToken
} from "../middlewares/auth.js";


const router = express.Router();


// ==========================================
// RUTAS DE AUTENTICACIÓN
// ==========================================


// REGISTRAR USUARIO
router.post(
    "/register",
    registro
);

//metodo: post
//ruta: http://localhost:3000/api/usuarios/register

// {
//     "nombre": "Angela",
//     "correo": "angela@gmail.com",
//     "telefono": "3001234567",
//     "password": "12345678"
// }



// VERIFICAR CUENTA CON CÓDIGO
router.post(
    "/verificar-cuenta",
    verificarCuenta
);

//metodo: post
//ruta: http://localhost:3000/api/usuarios/verificar-cuenta

// {
//     "correo": "angela@gmail.com",
//     "codigo": "583214"
// }





// INICIAR SESIÓN
router.post(
    "/login",
    login
);


//metodo: post
//ruta: http://localhost:3000/api/usuarios/login


// {
//     "correo": "angela@gmail.com",
//     "password": "12345678"
// }




// PERFIL PROTEGIDO
router.get(
    "/perfil",
    verificarToken,
    (req, res) => {
        return res.status(200).json({
            mensaje:
                "Token válido",
            usuario:
                req.usuario
        });
    }
);

// metodo: get
//ruta: http://localhost:3000/api/usuarios/perfil

//requiera autenticacion 

//en postman Authorization → Type → Bearer Token
//y en el campo del bearer Token colocas el token que te dio el inicio de sesion



export default router;