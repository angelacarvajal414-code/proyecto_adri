// ============================================================
// Reemplazar SOLO la función `editarUsuario` en:
// backend/controllers/usuarios-controller.js
// (no elimines otros comentarios // del archivo)
// ============================================================

// ACTUALIZAR USUARIO
export const editarUsuario = async (req, res) => {
    try {
        const { id } = req.params;
        const {
            nombre,
            correo,
            telefono,
            password,
            turno,
            rol
        } = req.body;

        const camposActualizar = {};

        if (nombre !== undefined) {
            camposActualizar.nombre = nombre;
        }

        if (correo !== undefined) {
            if (!esCorreoValido(correo)) {
                return res.status(400).json({
                    error: "Ingresa un correo electrónico válido"
                });
            }
            camposActualizar.correo = correo.trim().toLowerCase();
        }

        if (telefono !== undefined) {
            camposActualizar.telefono = telefono;
        }

        // El turno solamente puede ser modificado
        // por un administrador
        if (
            turno !== undefined &&
            req.usuario.rol === "administrador"
        ) {
            camposActualizar.turno = turno;
        }

        // Rol: solo administrador puede cambiarlo.
        // No se permite asignar "administrador" por esta vía.
        if (rol !== undefined && req.usuario.rol === "administrador") {
            const rolesPermitidos = ["cliente", "mesero", "cocina"];
            let r = String(rol).toLowerCase().trim();
            if (r === "cocinero") r = "cocina";
            if (r === "admin") r = "administrador";

            if (!rolesPermitidos.includes(r)) {
                return res.status(400).json({
                    error:
                        "Solo se permiten roles: cliente, mesero o cocina"
                });
            }
            camposActualizar.rol = r;
        }

        // Si se envía una nueva contraseña,
        // también se encripta
        if (password !== undefined) {
            if (typeof password !== "string" || password.length < 6) {
                return res.status(400).json({
                    error: "La contraseña debe tener mínimo 6 caracteres"
                });
            }
            camposActualizar.contraseña = await bcrypt.hash(password, 10);
        }

        if (Object.keys(camposActualizar).length === 0) {
            return res.status(400).json({
                error: "No se enviaron campos para actualizar"
            });
        }

        const { data, error } =
            await actualizarUsuario(
                id,
                camposActualizar
            );

        if (error) {
            return res.status(400).json({
                error: error.message
            });
        }

        if (!data) {
            return res.status(404).json({
                error: "Usuario no encontrado"
            });
        }

        return res.status(200).json({
            mensaje: "Usuario actualizado correctamente",
            usuario: sinContrasena(data)
        });

    } catch (error) {
        console.error("Error al actualizar usuario:", error);
        return res.status(500).json({
            error: "Error interno del servidor"
        });
    }
};
