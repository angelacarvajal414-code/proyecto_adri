import { supabase } from "../config/supabase.js";

import {
    crearPedido,
    obtenerPedidos,
    obtenerPedidoPorId,
    obtenerPedidosPorUsuario,
    actualizarEstadoPedido
} from "../models/pedido-model.js";

import {
    crearDetallePedido,
    obtenerDetallesPorPedido
} from "../models/detalle-pedido-model.js";

import {
    crearDetalleAdicional,
    obtenerAdicionalesPorDetalle
} from "../models/detalle-adicional-model.js";

import {
    obtenerProductoPorId,
    actualizarStock
} from "../models/producto-model.js";


// ==========================================
// CREAR PEDIDO
// ==========================================

export const crear = async (req, res) => {

    try {

        // ======================================
        // USUARIO AUTENTICADO
        // ======================================

        const cliente_id = req.usuario.id;


        const {
            mesa_id,
            productos
        } = req.body;


        // ======================================
        // VALIDAR PRODUCTOS
        // ======================================

        if (
            !productos ||
            !Array.isArray(productos) ||
            productos.length === 0
        ) {

            return res.status(400).json({
                error:
                    "El pedido debe contener al menos un producto"
            });

        }


        // ======================================
        // VALIDAR MESA
        // ======================================

        if (
            mesa_id === undefined ||
            mesa_id === null ||
            mesa_id === "" ||
            !Number.isInteger(Number(mesa_id)) ||
            Number(mesa_id) <= 0
        ) {
            return res.status(400).json({
                error:
                    "El mesa_id es obligatorio y debe ser un número entero mayor que 0"
            });
        }

        const mesaId = Number(mesa_id);
        const {
            data: mesa,
            error: errorMesa
        } = await supabase
            .from("mesas")
            .select("id, numero, estado")
            .eq("id", mesaId)
            .maybeSingle();

        if (errorMesa) {
            return res.status(500).json({
                error:
                    errorMesa.message
            });
        }

        if (!mesa) {
            return res.status(404).json({
                error:
                    "La mesa indicada no existe"
            });
        }

        // No permitimos realizar un pedido en una mesa que ya esté ocupada.
        if (
            mesa.estado &&
            mesa.estado.toLowerCase() === "ocupada"
        ) {
            return res.status(400).json({
                error:
                    `La mesa número ${mesa.numero} está ocupada`
            });
        }


        // ======================================
        // VALIDAR PRODUCTOS DEL PEDIDO
        // ======================================

        const detalles = [];

        let total = 0;


        // Evitar repetir el mismo elemento
        // del menú dentro del pedido

        const productosAgregados = new Set();


        for (const item of productos) {

            const {
                menu_id,
                cantidad,
                adicionales
            } = item;


            // ======================================
            // VALIDAR MENU_ID
            // ======================================

            if (!menu_id) {

                return res.status(400).json({
                    error:
                        "Todos los productos deben tener menu_id"
                });

            }


            // ======================================
            // EVITAR PRODUCTOS REPETIDOS
            // ======================================

            if (
                productosAgregados.has(
                    Number(menu_id)
                )
            ) {

                return res.status(400).json({
                    error:
                        "No puedes agregar el mismo producto del menú más de una vez al pedido"
                });

            }


            productosAgregados.add(
                Number(menu_id)
            );


            // ======================================
            // VALIDAR CANTIDAD
            // ======================================

            if (
                cantidad === undefined ||
                !Number.isInteger(Number(cantidad)) ||
                Number(cantidad) <= 0
            ) {

                return res.status(400).json({
                    error:
                        "La cantidad debe ser un número entero mayor que 0"
                });

            }


            // ======================================
            // BUSCAR ELEMENTO DEL MENÚ
            // ======================================

            const {
                data: elementoMenu,
                error: errorMenu
            } = await supabase
                .from("menu")
                .select(`
                    id,
                    producto_id,
                    categoria_id,
                    disponible,
                    productos (
                        id_producto,
                        nombre,
                        descripcion,
                        precio,
                        imagen,
                        stock,
                        disponibilidad
                    )
                `)
                .eq("id", menu_id)
                .maybeSingle();


            if (errorMenu) {

                return res.status(500).json({
                    error:
                        errorMenu.message
                });

            }


            if (!elementoMenu) {

                return res.status(404).json({
                    error:
                        `El elemento del menú ${menu_id} no existe`
                });

            }


            // ======================================
            // VALIDAR DISPONIBILIDAD DEL MENÚ
            // ======================================

            if (!elementoMenu.disponible) {

                return res.status(400).json({
                    error:
                        `El elemento del menú ${menu_id} no está disponible`
                });

            }


            // ======================================
            // OBTENER PRODUCTO
            // ======================================

            const producto =
                elementoMenu.productos;


            if (!producto) {

                return res.status(404).json({
                    error:
                        "El producto relacionado con el menú no existe"
                });

            }


            // ======================================
            // VALIDAR DISPONIBILIDAD DEL PRODUCTO
            // ======================================

            if (!producto.disponibilidad) {

                return res.status(400).json({
                    error:
                        `El producto "${producto.nombre}" no está disponible`
                });

            }


            // ======================================
            // VALIDAR STOCK
            // ======================================

            if (
                producto.stock <
                Number(cantidad)
            ) {

                return res.status(400).json({
                    error:
                        `Stock insuficiente para "${producto.nombre}". Stock disponible: ${producto.stock}`
                });

            }


            // ======================================
            // CALCULAR SUBTOTAL DEL PRODUCTO
            // ======================================

            const precioUnitario =
                Number(producto.precio);


            const subtotal =
                precioUnitario *
                Number(cantidad);


            // ======================================
            // VALIDAR ADICIONALES
            // ======================================

            let totalAdicionales = 0;

            const adicionalesValidados = [];


            if (adicionales !== undefined) {

                if (!Array.isArray(adicionales)) {

                    return res.status(400).json({
                        error:
                            "Los adicionales deben enviarse en un arreglo"
                    });

                }


                for (const adicional of adicionales) {

                    const {
                        adicional_id,
                        cantidad: cantidadAdicional
                    } = adicional;


                    // ==================================
                    // VALIDAR ID DEL ADICIONAL
                    // ==================================

                    if (!adicional_id) {

                        return res.status(400).json({
                            error:
                                "Cada adicional debe tener adicional_id"
                        });

                    }


                    // ==================================
                    // VALIDAR CANTIDAD
                    // ==================================

                    if (
                        cantidadAdicional === undefined ||
                        !Number.isInteger(
                            Number(cantidadAdicional)
                        ) ||
                        Number(cantidadAdicional) <= 0
                    ) {

                        return res.status(400).json({
                            error:
                                "La cantidad del adicional debe ser un número entero mayor que 0"
                        });

                    }


                    // ==================================
                    // BUSCAR ADICIONAL
                    // ==================================

                    const {
                        data: adicionalBD,
                        error: errorAdicional
                    } = await supabase
                        .from("adicionales")
                        .select(`
                            id,
                            nombre,
                            precio
                        `)
                        .eq("id", adicional_id)
                        .maybeSingle();


                    if (errorAdicional) {

                        return res.status(500).json({
                            error:
                                errorAdicional.message
                        });

                    }


                    if (!adicionalBD) {

                        return res.status(404).json({
                            error:
                                `El adicional ${adicional_id} no existe`
                        });

                    }


                    // ==================================
                    // CALCULAR PRECIO DEL ADICIONAL
                    // ==================================

                    const precioAdicional =
                        Number(adicionalBD.precio);


                    const subtotalAdicional =
                        precioAdicional *
                        Number(cantidadAdicional);


                    totalAdicionales +=
                        subtotalAdicional;


                    // ==================================
                    // GUARDAR ADICIONAL VALIDADO
                    // ==================================

                    adicionalesValidados.push({

                        adicional_id:
                            Number(adicional_id),

                        nombre:
                            adicionalBD.nombre,

                        precio:
                            precioAdicional,

                        cantidad:
                            Number(cantidadAdicional)

                    });

                }

            }


            // ======================================
            // SUMAR AL TOTAL
            // ======================================

            total +=
                subtotal +
                totalAdicionales;


            // ======================================
            // GUARDAR DETALLE TEMPORAL
            // ======================================

            detalles.push({

                menu_id:
                    Number(menu_id),

                producto_id:
                    producto.id_producto,

                nombre:
                    producto.nombre,

                cantidad:
                    Number(cantidad),

                precio:
                    precioUnitario,

                subtotal,

                adicionales:
                    adicionalesValidados

            });

        }


        // ======================================
        // CREAR PEDIDO
        // ======================================

        const {
            data: pedido,
            error: errorPedido
        } = await crearPedido({

            cliente_id,

            mesa_id:
                mesaId,

            total,

            estado:
                "Pendiente"

        });


        if (errorPedido) {

            return res.status(400).json({
                error:
                    errorPedido.message
            });

        }


        // ======================================
        // CREAR DETALLES Y ADICIONALES
        // ======================================

        const detallesCreados = [];

        const adicionalesCreados = [];


        for (const detalle of detalles) {

            // ==================================
            // CREAR DETALLE
            // ==================================

            const {
                data: detalleCreado,
                error: errorDetalle
            } = await crearDetallePedido({

                pedido_id:
                    pedido.id,

                menu_id:
                    detalle.menu_id,

                cantidad:
                    detalle.cantidad,

                subtotal:
                    detalle.subtotal

            });


            if (errorDetalle) {

                console.error(
                    "Error al crear detalle:",
                    errorDetalle
                );

                return res.status(400).json({
                    error:
                        errorDetalle.message
                });

            }


            detallesCreados.push({

                ...detalleCreado,

                producto_id:
                    detalle.producto_id,

                nombre:
                    detalle.nombre,

                precio:
                    detalle.precio

            });


            // ==================================
            // CREAR ADICIONALES DEL DETALLE
            // ==================================

            if (
                detalle.adicionales &&
                detalle.adicionales.length > 0
            ) {

                for (
                    const adicional
                    of detalle.adicionales
                ) {

                    const {
                        data: adicionalCreado,
                        error: errorAdicional
                    } = await crearDetalleAdicional({

                        detalle_pedido_id:
                            detalleCreado.id,

                        adicional_id:
                            adicional.adicional_id,

                        cantidad:
                            adicional.cantidad

                    });


                    if (errorAdicional) {

                        console.error(
                            "Error al crear adicional:",
                            errorAdicional
                        );

                        return res.status(400).json({
                            error:
                                errorAdicional.message
                        });

                    }


                    adicionalesCreados.push({

                        ...adicionalCreado,

                        nombre:
                            adicional.nombre,

                        precio:
                            adicional.precio

                    });

                }

            }

        }


        // ======================================
        // DESCONTAR STOCK
        // ======================================

        for (const detalle of detalles) {

            const {
                data: productoActual,
                error: errorProductoActual
            } = await obtenerProductoPorId(
                detalle.producto_id
            );


            if (
                errorProductoActual ||
                !productoActual
            ) {

                console.error(
                    "Error al consultar producto para actualizar stock:",
                    errorProductoActual
                );

                return res.status(500).json({
                    error:
                        "Error al consultar el producto para actualizar el stock"
                });

            }


            const nuevoStock =
                productoActual.stock -
                detalle.cantidad;


            const {
                error: errorActualizarStock
            } = await actualizarStock(
                detalle.producto_id,
                nuevoStock
            );


            if (errorActualizarStock) {

                console.error(
                    "Error al actualizar stock:",
                    errorActualizarStock
                );

                return res.status(500).json({
                    error:
                        "Error al actualizar el stock del producto"
                });

            }

        }


        // ======================================
        // RESPUESTA
        // ======================================

        return res.status(201).json({

            mensaje:
                "Pedido creado correctamente",

            pedido: {

                ...pedido,

                detalles:
                    detallesCreados,

                adicionales:
                    adicionalesCreados

            }

        });


    } catch (error) {

        console.error(
            "Error al crear pedido:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// LISTAR TODOS LOS PEDIDOS
// ==========================================

export const listarPedidos = async (req, res) => {

    try {

        const {
            data,
            error
        } = await obtenerPedidos();


        if (error) {

            return res.status(500).json({
                error:
                    error.message
            });

        }


        return res.status(200).json({
            pedidos: data
        });


    } catch (error) {

        console.error(
            "Error al listar pedidos:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// OBTENER PEDIDO POR ID
// ==========================================

export const obtenerPedido = async (req, res) => {

    try {

        const { id } = req.params;

        const usuario = req.usuario;


        // ======================================
        // BUSCAR PEDIDO
        // ======================================

        const {
            data: pedido,
            error
        } = await obtenerPedidoPorId(id);


        if (error) {

            return res.status(500).json({
                error:
                    error.message
            });

        }


        if (!pedido) {

            return res.status(404).json({
                error:
                    "Pedido no encontrado"
            });

        }


        // ======================================
        // VERIFICAR PERMISOS
        // ======================================

        const rolesAdministrativos = [
            "administrador",
            "mesero",
            "cocina"
        ];


        if (
            usuario.rol === "cliente" &&
            pedido.cliente_id !== usuario.id
        ) {

            return res.status(403).json({
                error:
                    "No tienes permiso para consultar este pedido"
            });

        }


        if (
            !rolesAdministrativos.includes(usuario.rol) &&
            usuario.rol !== "cliente"
        ) {

            return res.status(403).json({
                error:
                    "No tienes permisos para consultar pedidos"
            });

        }


        // ======================================
        // OBTENER DETALLES
        // ======================================

        const {
            data: detalles,
            error: errorDetalles
        } = await obtenerDetallesPorPedido(id);


        if (errorDetalles) {

            return res.status(500).json({
                error:
                    errorDetalles.message
            });

        }


        // ======================================
        // AGREGAR ADICIONALES
        // ======================================

        const detallesConAdicionales = [];


        for (const detalle of detalles) {

            const {
                data: adicionales,
                error: errorAdicionales
            } = await obtenerAdicionalesPorDetalle(
                detalle.id
            );


            if (errorAdicionales) {

                return res.status(500).json({
                    error:
                        errorAdicionales.message
                });

            }


            detallesConAdicionales.push({

                ...detalle,

                adicionales:
                    adicionales || []

            });

        }


        // ======================================
        // RESPUESTA
        // ======================================

        return res.status(200).json({

            pedido: {

                ...pedido,

                detalles:
                    detallesConAdicionales

            }

        });


    } catch (error) {

        console.error(
            "Error al obtener pedido:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// OBTENER PEDIDOS DEL USUARIO AUTENTICADO
// ==========================================

export const misPedidos = async (req, res) => {

    try {

        const cliente_id =
            req.usuario.id;


        const {
            data,
            error
        } = await obtenerPedidosPorUsuario(
            cliente_id
        );


        if (error) {

            return res.status(500).json({
                error:
                    error.message
            });

        }


        return res.status(200).json({
            pedidos: data
        });


    } catch (error) {

        console.error(
            "Error al obtener mis pedidos:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};


// ==========================================
// ACTUALIZAR ESTADO DEL PEDIDO
// ==========================================

export const cambiarEstado = async (req, res) => {

    try {

        const { id } = req.params;

        const { estado } = req.body;

        const rol = String(req.usuario?.rol ?? "")
            .toLowerCase()
            .trim();
        const esCliente = rol === "cliente";


        // ======================================
        // ESTADOS PERMITIDOS
        // ======================================
        // Flujo: Pendiente → Preparando → Listo → En camino → Entregado
        // Cancelado / Cancelado por cocina desde Pendiente o Preparando

        const siguienteEstado = {
            "Pendiente": "Preparando",
            "Preparando": "Listo",
            "Listo": "En camino",
            "En camino": "Entregado"
        };

        const estadosValidos = [
            "Preparando",
            "Listo",
            "En camino",
            "Entregado",
            "Cancelado",
            "Cancelado por cocina"
        ];


        // ======================================
        // VALIDAR ESTADO
        // ======================================

        if (!estadosValidos.includes(estado)) {

            return res.status(400).json({
                error:
                    "Estado no válido. Usa: Preparando, Listo, En camino, Entregado, Cancelado o Cancelado por cocina."
            });

        }

        const esCancelacion =
            estado === "Cancelado" ||
            estado === "Cancelado por cocina";

        // Cliente solo Cancelado (no "por cocina")
        if (esCliente && estado !== "Cancelado") {
            return res.status(403).json({
                error:
                    "El cliente solo puede cancelar un pedido pendiente."
            });
        }

        const {
            data: pedidoActual,
            error: errorPedido
        } = await obtenerPedidoPorId(id);

        if (errorPedido) {
            return res.status(500).json({
                error:
                    errorPedido.message
            });
        }

        if (!pedidoActual) {
            return res.status(404).json({
                error:
                    "Pedido no encontrado"
            });
        }

        // Cliente: solo su propio pedido
        if (esCliente) {
            const uid = String(req.usuario?.id ?? "");
            const pid = String(
                pedidoActual.cliente_id ??
                pedidoActual.usuario_id ??
                pedidoActual.id_usuario ??
                ""
            );
            if (!uid || uid !== pid) {
                return res.status(403).json({
                    error:
                        "Solo puedes cancelar tus propios pedidos."
                });
            }
        }

        if (esCancelacion) {
            const actual = pedidoActual.estado;
            const ok =
                actual === "Pendiente" ||
                actual === "Preparando";
            if (!ok) {
                return res.status(409).json({
                    error:
                        `Solo se puede cancelar desde Pendiente o Preparando (actual: ${actual}).`
                });
            }
        } else if (siguienteEstado[pedidoActual.estado] !== estado) {
            return res.status(409).json({
                error:
                    `Transición no permitida: ${pedidoActual.estado} → ${estado}.`
            });
        }


        // ======================================
        // ACTUALIZAR ESTADO
        // ======================================

        const {
            data,
            error
        } = await actualizarEstadoPedido(
            id,
            estado,
            pedidoActual.estado
        );


        if (error) {

            return res.status(400).json({
                error:
                    error.message
            });

        }


        if (!data) {

            return res.status(409).json({
                error:
                    "El estado del pedido cambió. Actualiza la pantalla e inténtalo de nuevo."
            });

        }


        return res.status(200).json({

            mensaje:
                "Estado del pedido actualizado correctamente",

            pedido: data

        });


    } catch (error) {

        console.error(
            "Error al cambiar estado:",
            error
        );

        return res.status(500).json({
            error:
                "Error interno del servidor"
        });

    }

};;;