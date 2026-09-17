import Groq from "groq-sdk";
import { supabase } from "../config/supabase.js";

const groq = new Groq({
    apiKey: process.env.GROQ_API_KEY
});

export const chatearConAdri = async (req, res) => {
    try {
        const { mensaje, sesionId, usuarioId } = req.body;

        if (typeof mensaje !== "string" || !mensaje.trim()) {
            return res.status(400).json({
                message: "Debes enviar un mensaje."
            });
        }

        const idSesionValido =
            sesionId || `restaurante_sesion_${Date.now()}`;

        const { data: productos, error: errorProductos } = await supabase
            .from("productos")
            .select("nombre, descripcion, precio");

        if (errorProductos) {
            console.error(errorProductos.message);

            return res.status(500).json({
                message: "Error al consultar productos."
            });
        }

        const catalogoTexto = (productos || [])
            .map(
                (producto) =>
                    `- ${producto.nombre}: $${Number(
                        producto.precio
                    ).toLocaleString("es-CO")} COP. ${producto.descripcion || ""}`
            )
            .join("\n");

        const completion = await groq.chat.completions.create({
            model: "openai/gpt-oss-20b",
            messages: [
                {
                    role: "system",
                    content: `
Eres el asesor virtual del restaurante "Rincón de Adri".
Sé amable, claro y conciso.

Carta disponible:
${catalogoTexto}

Responde en español. Indica precios únicamente cuando el cliente
pregunte por el menú o los precios.
`
                },
                {
                    role: "user",
                    content: mensaje.trim()
                }
            ],
            temperature: 0.3,
            max_tokens: 500
        });

        const respuestaTexto =
            completion.choices[0]?.message?.content ||
            "No pude generar una respuesta.";

        const { error: errorInsert } = await supabase
            .from("mensajes_chat")
            .insert([
                {
                    sesion_id: idSesionValido,
                    usuario_id: usuarioId || null,
                    emisor: "user",
                    mensaje: mensaje.trim()
                },
                {
                    sesion_id: idSesionValido,
                    usuario_id: usuarioId || null,
                    emisor: "bot",
                    mensaje: respuestaTexto
                }
            ]);

        if (errorInsert) {
            console.error("Error guardando historial:", errorInsert.message);
        }

        return res.status(200).json({
            respuesta: respuestaTexto,
            sesionId: idSesionValido
        });
    } catch (error) {
        console.error("Error en el chatbot:", error);

        return res.status(500).json({
            message: "Error al procesar la respuesta",
            error: error.message
        });
    }
};

export const obtenerHistorialAdri = async (req, res) => {
    try {
        const { sesionId } = req.params;

        const { data, error } = await supabase
            .from("mensajes_chat")
            .select("emisor, mensaje, created_at")
            .eq("sesion_id", sesionId)
            .order("created_at", { ascending: true });

        if (error) {
            return res.status(500).json({
                message: "Error al consultar historial",
                error: error.message
            });
        }

        return res.status(200).json({
            historial: data || []
        });
    } catch (error) {
        return res.status(500).json({
            message: "Error interno",
            error: error.message
        });
    }
};

