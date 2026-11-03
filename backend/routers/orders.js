import express from "express";
import { reportarRetraso } from "../controllers/reportes-retraso-controller.js";
import { verificarToken } from "../middlewares/auth.js";

const router = express.Router();

router.post("/report-delay", verificarToken, reportarRetraso);

export default router;
