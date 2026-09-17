import express from "express";

import {
    obtenerMesas,
    obtenerMesa,
    crear,
    editar,
    eliminar
} from "../controllers/mesas-controller.js";


const router =
    express.Router();


// ============================================================
// MESAS
// ============================================================


// GET - Obtener todas las mesas
// URL: http://localhost:3000/api/mesas/
// Body: No requiere
router.get(
    "/",
    obtenerMesas
);


// GET - Obtener una mesa por ID
// URL: http://localhost:3000/api/mesas/:id
// Ejemplo: http://localhost:3000/api/mesas/1
// Body: No requiere
router.get(
    "/:id",
    obtenerMesa
);


// POST - Crear una mesa
// URL: http://localhost:3000/api/mesas/
// Body:
//
// {
//     "numero": 1,
//     "estado": "Libre"
// }
//
router.post(
    "/",
    crear
);


// PUT - Actualizar una mesa
// URL: http://localhost:3000/api/mesas/:id
// Ejemplo: http://localhost:3000/api/mesas/1
// Body:
//
// {
//     "numero": 1,
//     "estado": "Ocupada"
// }
//
router.put(
    "/:id",
    editar
);


// DELETE - Eliminar una mesa
// URL: http://localhost:3000/api/mesas/:id
// Ejemplo: http://localhost:3000/api/mesas/1
// Body: No requiere
router.delete(
    "/:id",
    eliminar
);


export default router;