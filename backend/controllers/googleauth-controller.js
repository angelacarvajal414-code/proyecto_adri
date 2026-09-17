import "dotenv/config";
import jwt from "jsonwebtoken";
import { OAuth2Client } from "google-auth-library";

import {
	obtenerUsuarioPorCorreo,
	crearUsuarioGoogle,
	actualizarUsuario
} from "../models/user-model.js";

const client = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);

export const autenticarConGoogle = async (req, res) => {
	try {
		const { idToken } = req.body;

		if (!idToken) {
			return res.status(400).json({
				error: "El idToken de Google es requerido"
			});
		}

		if (!process.env.GOOGLE_CLIENT_ID || !process.env.JWT_SECRET) {
			console.error("Faltan GOOGLE_CLIENT_ID o JWT_SECRET en las variables de entorno");
			return res.status(500).json({
				error: "La autenticación con Google no está configurada"
			});
		}

		const ticket = await client.verifyIdToken({
			idToken,
			audience: process.env.GOOGLE_CLIENT_ID
		});

		const payload = ticket.getPayload();
		const {
			sub: googleId,
			email: correo,
			name: nombre,
			picture: avatar,
			email_verified: correoVerificado
		} = payload;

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

			if (!usuarioExistente.googleId) {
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
				const {
					data: usuarioActualizado,
					error: errorActualizacion
				} = await actualizarUsuario(
					usuarioExistente.id,
					camposActualizar
				);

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
			const {
				data: nuevoUsuario,
				error: errorCreacion
			} = await crearUsuarioGoogle({
				nombre: nombre || correo.split("@")[0],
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
				rol: usuarioFinal.rol,
				avatar: usuarioFinal.avatar || avatar || null
			}
		});
	} catch (error) {
		console.error("Error en autenticarConGoogle:", error);

		return res.status(401).json({
			error: "Token de Google inválido o expirado"
		});
	}
};
