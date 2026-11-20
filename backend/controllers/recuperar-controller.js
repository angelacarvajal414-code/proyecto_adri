import bcrypt from "bcrypt";
import { randomInt } from "node:crypto";

import {
    crearCodigoRecuperacion,
    obtenerCodigoValido,
    marcarComoUsado
} from "../models/recuperar-model.js";

import {
    obtenerUsuarioPorCorreo,
    actualizarUsuario
} from "../models/user-model.js";

import {
    EmailDeliveryError,
    enviarCorreoTransaccional
} from "../services/emailServices.js";

const esCorreoValido = (correo) =>
    typeof correo === "string" &&
    /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(correo.trim());

const normalizarCodigo = (codigo) =>
    typeof codigo === "string" ? codigo.trim() : String(codigo ?? "").trim();

// ==========================================
// SOLICITAR RECUPERACIÓN
// ==========================================
export const forgotPassword = async (req, res) => {
    try {
        const correo = typeof req.body?.correo === "string"
            ? req.body.correo.trim().toLowerCase()
            : "";

        if (!esCorreoValido(correo)) {
            return res.status(400).json({
                error: "El correo electrónico es requerido"
            });
        }

        const { data: usuario, error: errorUsuario } =
            await obtenerUsuarioPorCorreo(correo);

        if (errorUsuario) {
            console.error("Error al buscar usuario:", errorUsuario);
            return res.status(500).json({ error: "Error al consultar el usuario" });
        }

        if (!usuario) {
            return res.status(404).json({
                error: "No existe un usuario registrado con ese correo"
            });
        }

        const codigo = randomInt(100000, 1000000).toString();

        const { error: errorCodigo } = await crearCodigoRecuperacion(
            usuario.id,
            codigo
        );

        if (errorCodigo) {
            console.error("Error al guardar código:", errorCodigo);
            return res.status(500).json({
                error: "Error al crear el código de recuperación"
            });
        }

        await enviarCorreoTransaccional({
            emailDestino: correo,
            nombreDestino: usuario.nombre,
            asunto: "Código de recuperación - El Rincón de Adri",
            htmlContent: `
                <div style="font-family: Arial, sans-serif; max-width: 600px; margin: auto; padding: 25px; border: 1px solid #f0e6e6; border-radius: 10px; background-color: #ffffff;">
                    <h2 style="color: #B81418; text-align: center;">Recuperación de contraseña</h2>
                    <p>Hola <strong>${usuario.nombre}</strong>,</p>
                    <p>Recibimos una solicitud para recuperar tu contraseña.</p>
                    <p style="color: #B81418;">Tu código de verificación es:</p>
                    <div style="text-align: center; margin: 25px 0;">
                        <span style="font-size: 36px; font-weight: bold; letter-spacing: 8px; color: #B81418; background: #FDF2F4; padding: 12px 24px; border: 1px dashed #B81418; border-radius: 8px; display: inline-block;">
                            ${codigo}
                        </span>
                    </div>
                    <p>Este código es válido durante <strong style="color: #B81418;">15 minutos</strong>.</p>
                    <p>No compartas este código con ninguna persona.</p>
                    <p>Si no solicitaste recuperar tu contraseña, puedes ignorar este mensaje.</p>
                    <p>Gracias por confiar en <strong>El Rincón de Adri</strong>.</p>
                </div>
            `
        });

        return res.status(200).json({
            mensaje: "Código de recuperación enviado al correo"
        });
    } catch (error) {
        console.error(
            "Error al enviar código de recuperación:",
            error instanceof Error ? error.message : "Error desconocido"
        );
        if (error instanceof EmailDeliveryError) {
            return res.status(error.statusCode).json({ error: error.message });
        }
        return res.status(500).json({
            error: "No se pudo completar la solicitud de recuperación"
        });
    }
};

// ==========================================
// VALIDAR CÓDIGO (sin consumirlo)
// ==========================================
export const validateCode = async (req, res) => {
    try {
        const correo = typeof req.body?.correo === "string"
            ? req.body.correo.trim().toLowerCase()
            : "";
        const codigo = normalizarCodigo(req.body?.codigo);

        if (!esCorreoValido(correo) || !codigo) {
            return res.status(400).json({
                error: "Correo y código son obligatorios"
            });
        }

        if (!/^\d{6}$/.test(codigo)) {
            return res.status(400).json({
                error: "El código debe tener 6 dígitos"
            });
        }

        const { data: usuario, error: errorUsuario } =
            await obtenerUsuarioPorCorreo(correo);

        if (errorUsuario) {
            return res.status(500).json({ error: "Error al consultar el usuario" });
        }
        if (!usuario) {
            return res.status(404).json({ error: "Usuario no encontrado" });
        }

        const { data: codigoRecord, error: errorCodigo } =
            await obtenerCodigoValido(usuario.id, codigo);

        if (errorCodigo) {
            return res.status(500).json({ error: "Error al validar el código" });
        }

        if (!codigoRecord) {
            return res.status(400).json({
                error: "El código de recuperación es inválido o ha expirado"
            });
        }

        return res.status(200).json({
            mensaje: "Código válido",
            valido: true
        });
    } catch (error) {
        console.error("Error en validateCode:", error);
        return res.status(500).json({ error: "Error al validar el código" });
    }
};

// ==========================================
// VERIFICAR CÓDIGO Y CAMBIAR CONTRASEÑA
// ==========================================
export const verifyCode = async (req, res) => {
    try {
        const correo = typeof req.body?.correo === "string"
            ? req.body.correo.trim().toLowerCase()
            : "";
        const codigo = normalizarCodigo(req.body?.codigo);
        const nuevaContrasena = req.body?.nuevaContrasena;

        if (
            !esCorreoValido(correo) ||
            !codigo ||
            typeof nuevaContrasena !== "string" ||
            !nuevaContrasena
        ) {
            return res.status(400).json({
                error: "Correo, código y nueva contraseña son obligatorios"
            });
        }

        if (nuevaContrasena.length < 6) {
            return res.status(400).json({
                error: "La nueva contraseña debe tener mínimo 6 caracteres"
            });
        }

        if (!/^\d{6}$/.test(codigo)) {
            return res.status(400).json({
                error: "El código debe tener 6 dígitos"
            });
        }

        const { data: usuario, error: errorUsuario } =
            await obtenerUsuarioPorCorreo(correo);

        if (errorUsuario) {
            return res.status(500).json({ error: errorUsuario.message });
        }
        if (!usuario) {
            return res.status(404).json({ error: "Usuario no encontrado" });
        }

        const { data: codigoRecord, error: errorCodigo } =
            await obtenerCodigoValido(usuario.id, codigo);

        if (errorCodigo) {
            return res.status(500).json({ error: errorCodigo.message });
        }

        if (!codigoRecord) {
            return res.status(400).json({
                error: "El código de recuperación es inválido o ha expirado"
            });
        }

        const hashedPassword = await bcrypt.hash(nuevaContrasena, 10);

        // 1) Actualizar contraseña PRIMERO (si falla, el código sigue usable)
        const { error: errorActualizacion } = await actualizarUsuario(
            usuario.id,
            { contraseña: hashedPassword }
        );

        if (errorActualizacion) {
            console.error("Error al actualizar contraseña:", errorActualizacion);
            return res.status(500).json({
                error: "No se pudo actualizar la contraseña. Intenta de nuevo."
            });
        }

        // 2) Marcar código como usado DESPUÉS del cambio exitoso
        const { data: codigoUsado, error: errorMarcar } = await marcarComoUsado(
            codigoRecord.id_recuperacion
        );

        if (errorMarcar || !codigoUsado) {
            // La contraseña ya cambió; no bloqueamos al usuario.
            console.error(
                "Contraseña actualizada pero no se pudo marcar el código:",
                errorMarcar ?? "sin fila actualizada"
            );
        }

        try {
            await enviarCorreoTransaccional({
                emailDestino: correo,
                nombreDestino: usuario.nombre,
                asunto: "Contraseña actualizada - El Rincón de Adri",
                htmlContent: `
                <div style="font-family: Arial, sans-serif; max-width: 600px; margin: auto; padding: 25px;">
                    <h2>Contraseña actualizada</h2>
                    <p>Hola <strong>${usuario.nombre}</strong>,</p>
                    <p>Tu contraseña fue actualizada correctamente.</p>
                    <p>Si tú no realizaste este cambio, comunícate con el administrador del sistema.</p>
                    <p>Gracias por confiar en <strong>El Rincón de Adri</strong>.</p>
                </div>
                `
            });
        } catch (error) {
            console.error(
                "La contraseña se actualizó, pero no se pudo enviar el correo de notificación:",
                error
            );
        }

        return res.status(200).json({
            mensaje: "Contraseña actualizada correctamente"
        });
    } catch (error) {
        console.error("Error en verifyCode:", error);
        return res.status(500).json({
            error: "Error al verificar el código o cambiar la contraseña"
        });
    }
};
