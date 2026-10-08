import { randomUUID } from "crypto";
import Groq from "groq-sdk";
import { supabase } from "../config/supabase.js";

const groq = new Groq({
    apiKey: process.env.GROQ_API_KEY
});

export const chatearConAdri = async (req, res) => {
    try {
        const { mensaje, sesionId, usuarioId } = req.body;

        // Validar mensaje
        if (!mensaje || typeof mensaje !== "string" || !mensaje.trim()) {
            return res.status(400).json({
                message: "Debes enviar un mensaje válido."
            });
        }

        const mensajeLimpio = mensaje.trim();
        const idSesionValido = sesionId || randomUUID();

        // 1. Obtener catálogo de productos desde Supabase
        const { data: productos, error: errorProductos } = await supabase
            .from("productos")
            .select("id, nombre, descripcion, precio");

        if (errorProductos) {
            console.error("Error al consultar productos:", errorProductos.message);
            return res.status(500).json({
                message: "Error al consultar los productos del restaurante."
            });
        }

        // 2. Obtener historial previo de la sesión desde Supabase
        const { data: historial, error: errorHistorial } = await supabase
            .from("mensajes_chat")
            .select("emisor, mensaje, created_at")
            .eq("sesion_id", idSesionValido)
            .order("created_at", { ascending: true });

        if (errorHistorial) {
            console.error("Error al obtener historial:", errorHistorial.message);
            return res.status(500).json({
                message: "Error al consultar el historial de la conversación."
            });
        }

        // Mapear el historial para Groq
        const mensajesHistorial = (historial || []).map((item) => ({
            role: item.emisor === "user" || item.emisor === "usuario" ? "user" : "assistant",
            content: item.mensaje
        }));

        // Agregar el mensaje actual del usuario
        mensajesHistorial.push({
            role: "user",
            content: mensajeLimpio
        });

        // Formatear catálogo de productos para incluir en el System Prompt
        const productosParaGroq = (productos || []).map((producto) => ({
            id: String(producto.id || ""),
            nombre: producto.nombre || "",
            descripcion: producto.descripcion || "",
            precio: producto.precio
        }));

        // 3. Primer llamado a Groq: Análisis de la intención del mensaje
        const analisis = await groq.chat.completions.create({
            model: "openai/gpt-oss-20b",
            messages: [
                {
                    role: "system",
                    content: `
Eres el sistema encargado de interpretar mensajes de clientes del restaurante "Rincón de Adri".

Debes identificar:
1. Si el cliente quiere conocer un precio o el menú.
2. Qué producto específico está mencionando o consultando.
3. El ID del producto mencionado.

Debes entender:
- Lenguaje natural, frases completas y cortas.
- Abreviaciones, diminutivos y errores de escritura comunes.
- Modismos informales de comida y restaurante.

REGLAS STRICTAS:
- No inventes productos ni IDs.
- Solo puedes seleccionar productos de la lista proporcionada.
- Si no logras identificar un producto específico de la lista, deja el nombre y el ID vacíos.
- Si el mensaje actual no menciona un producto explícito pero la conversación previa sí, utiliza el último producto mencionado.

PRODUCTOS DEL RESTAURANTE:
${JSON.stringify(productosParaGroq, null, 2)}

Devuelve ÚNICAMENTE un objeto JSON válido con la siguiente estructura:
{
    "quiere_precio": true,
    "producto_mencionado": "Nombre del plato",
    "id_producto": "1"
}
`
                },
                ...mensajesHistorial
            ],
            response_format: {
                type: "json_object"
            },
            temperature: 0,
            max_completion_tokens: 512,
            reasoning_effort: "low",
            include_reasoning: false
        });

        const contenidoAnalisis = analisis.choices?.[0]?.message?.content;
        let resultadoAnalisis = { quiere_precio: false, producto_mencionado: "", id_producto: "" };

        if (contenidoAnalisis) {
            try {
                resultadoAnalisis = JSON.parse(contenidoAnalisis);
            } catch (e) {
                console.warn("No se pudo parsear el JSON del análisis, se continuará de forma estándar.");
            }
        }

        // Buscar producto analizado
        let productoSeleccionado = null;
        if (resultadoAnalisis.id_producto) {
            productoSeleccionado = (productos || []).find(
                (p) => String(p.id) === String(resultadoAnalisis.id_producto)
            );
        }

        // 4. Segundo llamado a Groq: Generar la respuesta final
        const contextoCatalogoTexto = (productos || [])
            .map(
                (p) =>
                    `- ${p.nombre}: $${Number(p.precio).toLocaleString("es-CO")} COP. ${p.descripcion || ""}`
            )
            .join("\n");

        let detalleProductoEncontrado = "";
        if (productoSeleccionado) {
            detalleProductoEncontrado = `
INFORMACIÓN DESTACADA DEL PRODUCTO CONSULTADO:
Plato: ${productoSeleccionado.nombre}
Precio real: $${Number(productoSeleccionado.precio).toLocaleString("es-CO")} COP
Descripción: ${productoSeleccionado.descripcion || "Sin descripción"}
`;
        }

        const completion = await groq.chat.completions.create({
            model: "openai/gpt-oss-20b",
            messages: [
                {
                    role: "system",
                    content: `
Eres el asesor virtual del restaurante "Rincón de Adri".
Sé amable, atento, claro y conciso.

REGLAS DE ATENCIÓN:
- Responde siempre en español.
- Todos los precios están exclusivamente en Pesos Colombianos (COP).
- Entiende lenguaje natural, abreviaciones y modismos de restaurante.
- Indica precios únicamente si el cliente pregunta por el menú, platos específicos o precios.
- Utiliza ÚNICAMENTE la información oficial provista.
- No inventes platos, precios ni ingredientes que no estén en la carta.
- No menciones bases de datos, APIs, Groq, Supabase ni programación.
- Responde siempre en texto plano (evita formatos innecesarios si no se requieren).

CARTA Y MENÚ DISPONIBLE DEL RESTAURANTE:
${contextoCatalogoTexto}

${detalleProductoEncontrado}
`
                },
                ...mensajesHistorial
            ],
            temperature: 0.3,
            max_completion_tokens: 1024,
            reasoning_effort: "low",
            include_reasoning: false
        });

        const respuestaTexto =
            completion.choices?.[0]?.message?.content ||
            "Lo siento, en este momento no pude procesar tu respuesta.";

        // 5. Guardar en Supabase tanto la pregunta como la respuesta
        const { error: errorInsert } = await supabase
            .from("mensajes_chat")
            .insert([
                {
                    sesion_id: idSesionValido,
                    usuario_id: usuarioId || null,
                    emisor: "user",
                    mensaje: mensajeLimpio
                },
                {
                    sesion_id: idSesionValido,
                    usuario_id: usuarioId || null,
                    emisor: "bot",
                    mensaje: respuestaTexto
                }
            ]);

        if (errorInsert) {
            console.error("Error al guardar mensajes en el historial:", errorInsert.message);
        }

        // 6. Respuesta JSON compatible con el Frontend de Flutter
        return res.status(200).json({
            respuesta: respuestaTexto,
            sesionId: idSesionValido
        });

    } catch (error) {
        console.error("Error en chatearConAdri:", error);
        return res.status(500).json({
            message: "Error interno al procesar la respuesta",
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
            message: "Error interno al obtener el historial",
            error: error.message
        });
    }
};