import "dotenv/config";
import jwt from "jsonwebtoken";
import { OAuth2Client } from "google-auth-library";

import {
	obtenerUsuarioPorCorreo,
	crearUsuarioGoogle,
	actualizarUsuario
} from "../models/user-model.js";

const oauthClient = new OAuth2Client();

/** Web + Android Client IDs (audience del idToken puede ser cualquiera). */
function audiencias() {
	const web =
		(process.env.GOOGLE_CLIENT_ID || "").trim() ||
		"929559927183-d8qndb2b0ejqdu3hl5c013rq7906mkj7.apps.googleusercontent.com";
	const android =
		(process.env.GOOGLE_ANDROID_CLIENT_ID || "").trim() ||
		"929559927183-2uvts82r1c02k5sjl08iiknq56munck1.apps.googleusercontent.com";
	const extras = (process.env.GOOGLE_CLIENT_IDS || "")
		.split(",")
		.map((s) => s.trim())
		.filter(Boolean);
	return [...new Set([web, android, ...extras].filter(Boolean))];
}

function peekAud(idToken) {
	try {
		const part = idToken.split(".")[1];
		if (!part) return null;
		const json = Buffer.from(
			part.replace(/-/g, "+").replace(/_/g, "/"),
			"base64"
		).toString("utf8");
		const payload = JSON.parse(json);
		return payload.aud || payload.azp || null;
	} catch {
		return null;
	}
}

export const autenticarConGoogle = async (req, res) => {
	try {
		const { idToken } = req.body;

		if (!idToken) {
			return res.status(400).json({
				error: "El idToken de Google es requerido"
			});
		}

		if (!process.env.JWT_SECRET) {
			console.error("Falta JWT_SECRET");
			return res.status(500).json({
				error: "JWT no configurado en el servidor"
			});
		}

		const audiences = audiencias();
		let ticket;
		try {
			ticket = await oauthClient.verifyIdToken({
				idToken,
				audience: audiences
			});
		} catch (verifyErr) {
			const audToken = peekAud(idToken);
			console.error("verifyIdToken falló:", verifyErr?.message);
			console.error("aud del token:", audToken);
			console.error("audiences esperadas:", audiences);
			return res.status(401).json({
				error: "Token de Google inválido o expirado",
				detalle: verifyErr?.message || String(verifyErr),
				aud_recibido: audToken,
				aud_esperados: audiences
			});
		}

		const payload = ticket.getPayload();
		const googleId = payload.sub;
		const correo = (payload.email || "").trim().toLowerCase();
		const nombre = payload.name || (correo ? correo.split("@")[0] : "Usuario");
		const avatar = payload.picture || null;
		const correoVerificado = payload.email_verified === true;

		if (!correo || !correoVerificado) {
			return res.status(401).json({
				error: "La cuenta de Google no tiene un correo verificado"
			});
		}

		const {
			data: usuarioExistente,
			error: errorBusqueda
		} = await obtenerUsuarioPorCorreo(correo);

		if (errorBusqueda) {
			return res.status(500).json({
				error: "Error al consultar el usuario",
				detalle: errorBusqueda.message
			});
		}

		let usuarioFinal;

		if (usuarioExistente) {
			const camposActualizar = {};
			if (!usuarioExistente.googleId && !usuarioExistente.google_id) {
				camposActualizar.googleId = googleId;
			}
			if (!usuarioExistente.avatar && avatar) {
				camposActualizar.avatar = avatar;
			}
			if (!usuarioExistente.isverified) {
				camposActualizar.isverified = true;
			}
			usuarioFinal = usuarioExistente;
			if (Object.keys(camposActualizar).length > 0) {
				const { data: usuarioActualizado, error: errorActualizacion } =
					await actualizarUsuario(usuarioExistente.id, camposActualizar);
				if (errorActualizacion) {
					return res.status(500).json({
						error: "Error al vincular el usuario con Google",
						detalle: errorActualizacion.message
					});
				}
				usuarioFinal = usuarioActualizado || {
					...usuarioExistente,
					...camposActualizar
				};
			}
		} else {
			const { data: nuevoUsuario, error: errorCreacion } =
				await crearUsuarioGoogle({
					nombre,
					correo,
					googleId,
					avatar,
					rol: "cliente"
				});
			if (errorCreacion) {
				return res.status(500).json({
					error: "Error al registrar el usuario en Supabase",
					detalle: errorCreacion.message
				});
			}
			usuarioFinal = Array.isArray(nuevoUsuario)
				? nuevoUsuario[0]
				: nuevoUsuario;
		}

		if (!usuarioFinal) {
			return res.status(500).json({
				error: "No se pudo obtener el usuario autenticado"
			});
		}

		const token = jwt.sign(
			{
				id: usuarioFinal.id,
				nombre: usuarioFinal.nombre,
				correo: usuarioFinal.correo,
				rol: usuarioFinal.rol
			},
			process.env.JWT_SECRET,
			{ expiresIn: "1h" }
		);

		return res.status(200).json({
			mensaje: usuarioExistente
				? "Inicio de sesión exitoso con Google"
				: "Registro exitoso con Google",
			token,
			usuario: {
				id: usuarioFinal.id,
				nombre: usuarioFinal.nombre,
				correo: usuarioFinal.correo,
				telefono: usuarioFinal.telefono ?? "",
				rol: usuarioFinal.rol,
				avatar: usuarioFinal.avatar || avatar || null
			}
		});
	} catch (error) {
		console.error("Error en autenticarConGoogle:", error);
		return res.status(500).json({
			error: "Error interno al autenticar con Google",
			detalle: error?.message || String(error)
		});
	}
};
