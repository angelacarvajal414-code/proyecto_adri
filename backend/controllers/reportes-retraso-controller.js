import { supabase } from "../config/supabase.js";
import { enviarNotificacionRetraso } from "../services/whatsapp-service.js";

export const reportarRetraso = async (req, res) => {
    const body = req.body;
    const orderId = body?.order_id;
    const userId = body?.user_id;
    const reason = body?.reason ?? body?.message;
    const authenticatedUserId = req.usuario?.id;
    const tokenUserName = req.usuario?.nombre;
    const userName =
        typeof tokenUserName === "string" && tokenUserName.trim().length > 0
            ? tokenUserName
            : body?.user_name;

    if (
        !(typeof orderId === "string" ||
            (typeof orderId === "number" && Number.isFinite(orderId))) ||
        String(orderId).trim().length === 0 ||
        String(orderId).length > 100 ||
        !(typeof userId === "string" ||
            (typeof userId === "number" && Number.isFinite(userId))) ||
        String(userId).trim().length === 0 ||
        typeof userName !== "string" ||
        userName.trim().length === 0 ||
        userName.trim().length > 120 ||
        typeof reason !== "string" ||
        reason.trim().length < 3 ||
        reason.trim().length > 1000
    ) {
        return res.status(400).json({
            error: "order_id, user_id, user_name y un motivo de 3 a 1000 caracteres son obligatorios"
        });
    }

    if (
        authenticatedUserId === undefined ||
        String(userId).trim() !== String(authenticatedUserId)
    ) {
        return res.status(403).json({
            error: "El usuario del reporte no coincide con la sesión autenticada"
        });
    }

    try {
        const { data: pedido, error: errorPedido } = await supabase
            .from("pedidos")
            .select("id, cliente_id")
            .eq("id", orderId)
            .maybeSingle();

        if (errorPedido) {
            throw errorPedido;
        }

        if (!pedido) {
            return res.status(404).json({ error: "Pedido no encontrado" });
        }

        if (String(pedido.cliente_id) !== String(authenticatedUserId)) {
            return res.status(403).json({
                error: "No tienes permiso para reportar este pedido"
            });
        }

        const incidencia = {
            order_id: String(pedido.id),
            user_id: String(authenticatedUserId),
            user_name: userName.trim(),
            reason: reason.trim()
        };
        const { error: errorReporte } = await supabase
            .from("reportes_retraso")
            .insert(incidencia);

        if (errorReporte) {
            throw errorReporte;
        }

        try {
            await enviarNotificacionRetraso({
                adminPhoneNumber: process.env.ADMIN_PHONE_NUMBER,
                userName: incidencia.user_name,
                orderId: incidencia.order_id,
                reason: incidencia.reason
            });
        } catch (error) {
            console.error("Error notificando el retraso por WhatsApp:", error);
            return res.status(500).json({
                error: "El reporte quedó registrado, pero no se pudo notificar al administrador"
            });
        }

        return res.status(200).json({
            status: "success",
            message: "Reporte registrado y notificado al administrador"
        });
    } catch (error) {
        console.error("Error registrando el reporte de retraso:", error);
        return res.status(500).json({
            error: "No se pudo registrar el reporte de retraso"
        });
    }
};
