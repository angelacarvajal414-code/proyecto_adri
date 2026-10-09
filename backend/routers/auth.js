import express from "express";
import {
    registro,
    login,
    verificarCuenta,
    reenviarCodigoVerificacion
} from "../controllers/auth-controller.js";

import {
    autenticarConGoogle
} from "../controllers/googleauth-controller.js";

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
//ruta: http://localhost:3000/api/auth/register

// // // {
// // //     "nombre": "Angela",
// // //     "correo": "angela@gmail.com",
// // //     "telefono": "3001234567",
// // //     "password": "12345678"
// // // }



// VERIFICAR CUENTA CON CÓDIGO
router.post(
    "/verificar-cuenta",
    verificarCuenta
);

router.post(
    "/reenviar-codigo",
    reenviarCodigoVerificacion
);

//metodo: post
//ruta: http://localhost:3000/api/auth/verificar-cuenta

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
//ruta: http://localhost:3000/api/auth/login


// {
//     "correo": "angela@gmail.com",
//     "password": "12345678"
// }

// INICIAR SESIÓN O REGISTRARSE CON GOOGLE
router.post(
    "/google",
    autenticarConGoogle
);
//metodo: post
//ruta: http://localhost:3000/api/auth/google
// {
//     "idToken": "eyJhbGciOiJSUzI1NiIsImtpZCI6IjY0YjQ1YzE3M2Q4ZDIyYjA5N2I0ZWI3YjQ1ZDI3YjE0YzQ5Y2M4ZGIiLCJ0eXAiOiJKV1QifQ.eyJhenAiOiIxMDk5NzA3NjM4OTAtcG9mZ2FvNnRrZ2VtZ3BqM2V0aG9mM3FvNnR1cG9hLmFwcHMuZ29vZ2xldXNlcmNvbnRlbnQuY29tIiwiYXVkIjoiMTA5OTcwNzYzODkwLXBob2dhbzZ0a2dlbWdwanNldGhvZjNxbzZ0dXBvYS5hcHBzLmdvb2dsZXVzZXJjb250ZW50LmNvbSIsImVtYWlsIjoiYW5nZWxhQGdtYWlsLmNvbSIsImVtYWxzX3ZlcmlmaWVkIjp0cnVlLCJpYXQiOjE3MTI4MjU1MzksIm5iZiI6MTcxMjgyNTUzOSwiZXhwIjoxNzEyODI5MTM5LCJzdWIiOiIxMDk5NzA3NjM4OTAiLCJnaXZlbl9uYW1lIjoiQW5nZWxhIiwiZmFtaWx5X25hbWUiOiJEaWF6In0.7g8y7f8s8f8s8f8s8f8s8f8s8f8s8f8s8f8s8f8s8f8s8f8s8f8s8f8s8f8s"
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
//ruta: http://localhost:3000/api/auth/perfil

//requiera autenticacion 

//en postman Authorization → Type → Bearer Token
//y en el campo del bearer Token colocas el token que te dio el inicio de sesion



export default router;