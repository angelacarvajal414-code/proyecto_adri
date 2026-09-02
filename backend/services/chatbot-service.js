import { obtenerProductosDisponibles } from "../models/producto-model.js";
import { obtenerPedidoActivoPorUsuario } from "../models/pedido-model.js";
import {obtenerDetallesPedidoConProductos} from "../models/detalle-pedido-model.js";


// ==========================================
// BUSCAR PRODUCTO POR NOMBRE
// ==========================================

const buscarProductoPorNombre = (
    texto,
    productos
) => {

    return productos.find((producto) => {

        const nombreProducto =
            producto.nombre
                .toLowerCase()
                .trim();

        return texto.includes(nombreProducto);

    });

};


// ==========================================
// PROCESAR MENSAJE DEL CHATBOT
// ==========================================

export const procesarMensaje = async (
    mensaje,
    id_usuario
) => {

    try {

        // ======================================
        // NORMALIZAR MENSAJE
        // ======================================

        const texto =
            mensaje
                .toLowerCase()
                .trim();


        // ======================================
        // VALIDAR MENSAJE
        // ======================================

        if (!texto) {

            return (
                "😊 Por favor escribe un mensaje " +
                "para poder ayudarte."
            );

        }


        // ======================================
        // CONSULTAR PEDIDO DEL USUARIO
        // ======================================

        if (
            texto.includes("pedido") &&
            (
                texto.includes("estado") ||
                texto.includes("como va") ||
                texto.includes("cómo va") ||
                texto.includes("donde") ||
                texto.includes("dónde") ||
                texto.includes("qué pedí") ||
                texto.includes("que pedi") ||
                texto.includes("productos")
            )
        ) {

            const {
                data: pedido,
                error
            } = await obtenerPedidoActivoPorUsuario(
                id_usuario
            );


            if (error) {

                console.error(
                    "Error al consultar pedido:",
                    error
                );

                return (
                    "Lo siento, no pude consultar " +
                    "la información de tu pedido."
                );

            }


            if (!pedido) {

                return (
                    "😊 No tienes actualmente un " +
                    "pedido en preparación o en camino."
                );

            }


            // ==================================
            // CONSULTAR PRODUCTOS DEL PEDIDO
            // ==================================

            if (
                texto.includes("qué pedí") ||
                texto.includes("que pedi") ||
                (
                    texto.includes("productos") &&
                    texto.includes("pedido")
                )
            ) {

                const {
                    data: detalles,
                    error: errorDetalles
                } = await obtenerDetallesPedidoConProductos(
                    pedido.id_pedido
                );


                if (errorDetalles) {

                    console.error(
                        "Error al consultar detalles:",
                        errorDetalles
                    );

                    return (
                        "Lo siento, no pude consultar " +
                        "los productos de tu pedido."
                    );

                }


                if (
                    !detalles ||
                    detalles.length === 0
                ) {

                    return (
                        "Tu pedido no tiene productos " +
                        "registrados."
                    );

                }


                let respuesta =
                    "🧾 Estos son los productos de tu pedido:\n\n";


                for (const detalle of detalles) {

                    const nombre =
                        detalle.productos?.nombre ||
                        "Producto";


                    respuesta +=
                        `• ${nombre} x${detalle.cantidad}\n`;

                }


                const total =
                    Number(
                        pedido.total
                    ).toLocaleString("es-CO");


                respuesta +=
                    `\n💰 Total: $${total}`;


                return respuesta;

            }


            // ==================================
            // CONVERTIR ESTADO
            // ==================================

            let estadoTexto = "";

            let emoji = "";


            switch (pedido.estado) {

                case "preparando":

                    estadoTexto =
                        "Tu pedido está siendo preparado";

                    emoji = "🟡";

                    break;


                case "en_camino":

                    estadoTexto =
                        "Tu pedido está en camino";

                    emoji = "🔵";

                    break;


                default:

                    estadoTexto =
                        `El estado de tu pedido es ${pedido.estado}`;

                    emoji = "ℹ️";

                    break;

            }


            // ==================================
            // FORMATEAR TOTAL
            // ==================================

            const total =
                Number(
                    pedido.total
                ).toLocaleString("es-CO");


            return (
                `${emoji} ${estadoTexto}.\n\n` +
                `🧾 Pedido: ${pedido.id_pedido}\n` +
                `💰 Total: $${total}`
            );

        }


        // ======================================
        // CONSULTAR PRODUCTOS
        // ======================================

        const {
            data: productos,
            error
        } = await obtenerProductosDisponibles();


        if (error) {

            console.error(
                "Error al consultar productos:",
                error
            );

            return (
                "Lo siento, en este momento no puedo " +
                "consultar nuestro menú."
            );

        }


        const productosDisponibles =
            productos || [];


        // ======================================
        // BUSCAR PRODUCTO ESPECÍFICO
        // ======================================

        const productoEncontrado =
            buscarProductoPorNombre(
                texto,
                productosDisponibles
            );


        if (productoEncontrado) {

            const precio =
                Number(
                    productoEncontrado.precio
                ).toLocaleString("es-CO");


            // ==================================
            // CONSULTAR PRECIO
            // ==================================

            if (
                texto.includes("precio") ||
                texto.includes("cuanto") ||
                texto.includes("cuánto") ||
                texto.includes("vale") ||
                texto.includes("costo") ||
                texto.includes("cuesta")
            ) {

                return (
                    `💰 ${productoEncontrado.nombre} ` +
                    `tiene un precio de $${precio}.`
                );

            }


            // ==================================
            // CONSULTAR DISPONIBILIDAD
            // ==================================

            if (
                texto.includes("disponible") ||
                texto.includes("hay") ||
                texto.includes("tienen")
            ) {

                return (
                    `✅ Sí, ${productoEncontrado.nombre} ` +
                    "está disponible actualmente."
                );

            }


            // ==================================
            // INFORMACIÓN DEL PRODUCTO
            // ==================================

            if (
                texto.includes("informacion") ||
                texto.includes("información") ||
                texto.includes("descripcion") ||
                texto.includes("descripción") ||
                texto.includes("dame")
            ) {

                const descripcion =
                    productoEncontrado.descripcion ||
                    "No tenemos una descripción disponible.";


                return (
                    `🍽️ ${productoEncontrado.nombre}\n\n` +
                    `${descripcion}\n\n` +
                    `💰 Precio: $${precio}`
                );

            }


            // ==================================
            // RESPUESTA GENERAL DEL PRODUCTO
            // ==================================

            return (
                `🍽️ ${productoEncontrado.nombre}\n\n` +
                `${productoEncontrado.descripcion || "Producto disponible en nuestro menú."}\n\n` +
                `💰 Precio: $${precio}`
            );

        }


        // ======================================
        // SALUDO
        // ======================================

        if (
            texto.includes("hola") ||
            texto.includes("buenas") ||
            texto.includes("buenos dias") ||
            texto.includes("buenas tardes") ||
            texto.includes("buenas noches")
        ) {

            return (
                "¡Hola! 👋 Soy el asistente virtual de " +
                "El Rincón de Adri. " +
                "¿En qué puedo ayudarte?"
            );

        }


        // ======================================
        // CONSULTAR MENÚ
        // ======================================

        if (
            texto.includes("menu") ||
            texto.includes("menú") ||
            texto.includes("productos") ||
            texto.includes("comida") ||
            texto.includes("almuerzo") ||
            texto.includes("almuerzos")
        ) {

            if (
                productosDisponibles.length === 0
            ) {

                return (
                    "En este momento no tenemos " +
                    "productos disponibles."
                );

            }


            let respuesta =
                "🍽️ Estos son nuestros productos disponibles:\n\n";


            for (
                const producto
                of productosDisponibles
            ) {

                respuesta +=
                    `• ${producto.nombre} - $${Number(producto.precio).toLocaleString("es-CO")}\n`;

            }


            respuesta +=
                "\n¿Quieres información sobre alguno de ellos?";


            return respuesta;

        }


        // ======================================
        // CONSULTAR PRECIOS
        // ======================================

        if (
            texto.includes("precio") ||
            texto.includes("precios") ||
            texto.includes("cuanto cuesta") ||
            texto.includes("cuánto cuesta")
        ) {

            if (
                productosDisponibles.length === 0
            ) {

                return (
                    "En este momento no tenemos " +
                    "productos disponibles."
                );

            }


            let respuesta =
                "💰 Estos son nuestros precios:\n\n";


            for (
                const producto
                of productosDisponibles
            ) {

                respuesta +=
                    `• ${producto.nombre}: $${Number(producto.precio).toLocaleString("es-CO")}\n`;

            }


            return respuesta;

        }


        // ======================================
        // CONSULTAR DISPONIBILIDAD
        // ======================================

        if (
            texto.includes("disponible") ||
            texto.includes("disponibilidad") ||
            texto.includes("hay comida")
        ) {

            if (
                productosDisponibles.length === 0
            ) {

                return (
                    "Actualmente no tenemos " +
                    "productos disponibles."
                );

            }


            return (
                `Sí 😊 Tenemos ${productosDisponibles.length} ` +
                "productos disponibles actualmente. " +
                "Puedes preguntarme por nuestro menú."
            );

        }


        // ======================================
        // DESPEDIDA
        // ======================================

        if (
            texto.includes("gracias") ||
            texto.includes("adios") ||
            texto.includes("adiós") ||
            texto.includes("chao")
        ) {

            return (
                "¡Con mucho gusto! 😊 " +
                "Esperamos verte pronto en " +
                "El Rincón de Adri. 🍽️"
            );

        }


        // ======================================
        // RESPUESTA POR DEFECTO
        // ======================================

        return (
            "😊 Puedo ayudarte con información sobre " +
            "nuestro menú, precios, productos disponibles " +
            "y el estado de tu pedido. " +
            "¿Qué deseas consultar?"
        );


    } catch (error) {

        console.error(
            "Error procesando mensaje del chatbot:",
            error
        );

        return (
            "Lo siento, ocurrió un problema. " +
            "Por favor intenta nuevamente."
        );

    }

};