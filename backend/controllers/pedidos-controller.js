import {
    crearPedido,
    obtenerPedidos,
    obtenerPedidoPorId,
    obtenerPedidosPorUsuario,
    actualizarEstadoPedido
} from "../models/pedido-model.js";

import {
    crearDetallesPedido,
    obtenerDetallesPorPedido
} from "../models/detalle-pedido-model.js";

import {
    crearDetallesAdicionales,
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

        // El usuario sale del JWT
        const id_usuario = req.usuario.id_usuario;

        const {
            numero_mesa,
            productos
        } = req.body;


        // ======================================
        // VALIDACIONES INICIALES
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


        if (
            numero_mesa !== undefined &&
            numero_mesa !== null &&
            Number(numero_mesa) <= 0
        ) {

            return res.status(400).json({
                error:
                    "El número de mesa debe ser mayor que 0"
            });

        }


        // ======================================
        // VALIDAR PRODUCTOS
        // ======================================

        const detalles = [];

        let total = 0;


        // Evitar productos repetidos
        const productosAgregados = new Set();


        for (const item of productos) {

            const {
                id_producto,
                cantidad,
                adicionales
            } = item;


            // ======================================
            // VALIDAR PRODUCTO
            // ======================================

            if (!id_producto) {

                return res.status(400).json({
                    error:
                        "Todos los productos deben tener id_producto"
                });

            }


            // Evitar productos repetidos
            if (productosAgregados.has(id_producto)) {

                return res.status(400).json({
                    error:
                        "No puedes agregar el mismo producto más de una vez al pedido"
                });

            }

            productosAgregados.add(id_producto);


            // ======================================
            // VALIDAR CANTIDAD
            // ======================================

            if (
                cantidad === undefined ||
                Number(cantidad) <= 0 ||
                !Number.isInteger(Number(cantidad))
            ) {

                return res.status(400).json({
                    error:
                        "La cantidad debe ser un número entero mayor que 0"
                });

            }


            // ======================================
            // BUSCAR PRODUCTO
            // ======================================

            const {
                data: producto,
                error: errorProducto
            } = await obtenerProductoPorId(id_producto);


            if (errorProducto) {

                return res.status(500).json({
                    error: errorProducto.message
                });

            }


            if (!producto) {

                return res.status(404).json({
                    error:
                        `El producto ${id_producto} no existe`
                });

            }


            // ======================================
            // VALIDAR DISPONIBILIDAD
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

            if (producto.stock < Number(cantidad)) {

                return res.status(400).json({
                    error:
                        `Stock insuficiente para "${producto.nombre}"`
                });

            }


            // ======================================
            // CALCULAR SUBTOTAL DEL PRODUCTO
            // ======================================

            const precioUnitario =
                Number(producto.precio);


            const subtotal =
                precioUnitario * Number(cantidad);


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
                        nombre_adicional,
                        precio,
                        cantidad: cantidadAdicional
                    } = adicional;


                    // Validar nombre
                    if (!nombre_adicional) {

                        return res.status(400).json({
                            error:
                                "Cada adicional debe tener un nombre"
                        });

                    }


                    // Validar precio
                    if (
                        precio === undefined ||
                        Number(precio) < 0
                    ) {

                        return res.status(400).json({
                            error:
                                `El precio del adicional "${nombre_adicional}" no es válido`
                        });

                    }


                    // Validar cantidad
                    if (
                        cantidadAdicional === undefined ||
                        Number(cantidadAdicional) <= 0 ||
                        !Number.isInteger(
                            Number(cantidadAdicional)
                        )
                    ) {

                        return res.status(400).json({
                            error:
                                `La cantidad del adicional "${nombre_adicional}" no es válida`
                        });

                    }


                    // Calcular subtotal del adicional
                    const subtotalAdicional =
                        Number(precio) *
                        Number(cantidadAdicional);


                    totalAdicionales +=
                        subtotalAdicional;


                    // Guardar adicional validado
                    adicionalesValidados.push({

                        nombre_adicional,

                        precio:
                            Number(precio),

                        cantidad:
                            Number(cantidadAdicional)

                    });

                }

            }


            // ======================================
            // SUMAR AL TOTAL DEL PEDIDO
            // ======================================

            total +=
                subtotal +
                totalAdicionales;


            // ======================================
            // GUARDAR DETALLE TEMPORALMENTE
            // ======================================

            detalles.push({

                id_producto,

                cantidad:
                    Number(cantidad),

                precio_unitario:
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

            id_usuario,

            numero_mesa:
                numero_mesa || null,

            total,

            estado: "preparando"

        });


        if (errorPedido) {

            return res.status(400).json({
                error:
                    errorPedido.message
            });

        }


        // ======================================
        // PREPARAR DETALLES
        // ======================================

        const detallesParaGuardar =
            detalles.map((detalle) => ({

                id_pedido:
                    pedido.id_pedido,

                id_producto:
                    detalle.id_producto,

                cantidad:
                    detalle.cantidad,

                precio_unitario:
                    detalle.precio_unitario,

                subtotal:
                    detalle.subtotal

            }));


        // ======================================
        // CREAR DETALLES DEL PEDIDO
        // ======================================

        const {
            data: detallesCreados,
            error: errorDetalles
        } = await crearDetallesPedido(
            detallesParaGuardar
        );


        if (errorDetalles) {

            return res.status(400).json({
                error:
                    errorDetalles.message
            });

        }


        // ======================================
        // PREPARAR ADICIONALES
        // ======================================

        const adicionalesParaGuardar = [];


        for (let i = 0; i < detalles.length; i++) {

            const detalleOriginal =
                detalles[i];

            const detalleCreado =
                detallesCreados[i];


            if (
                detalleOriginal.adicionales &&
                detalleOriginal.adicionales.length > 0
            ) {

                for (
                    const adicional
                    of detalleOriginal.adicionales
                ) {

                    adicionalesParaGuardar.push({

                        id_detalle:
                            detalleCreado.id_detalle,

                        nombre_adicional:
                            adicional.nombre_adicional,

                        precio:
                            adicional.precio,

                        cantidad:
                            adicional.cantidad

                    });

                }

            }

        }


        // ======================================
        // CREAR ADICIONALES
        // ======================================

        let adicionalesCreados = [];


        if (
            adicionalesParaGuardar.length > 0
        ) {

            const {
                data,
                error
            } = await crearDetallesAdicionales(
                adicionalesParaGuardar
            );


            if (error) {

                return res.status(400).json({
                    error:
                        error.message
                });

            }


            adicionalesCreados = data;

        }


        // ======================================
        // DESCONTAR STOCK
        // ======================================

        for (const detalle of detalles) {

            const {
                data: productoActual,
                error: errorProductoActual
            } = await obtenerProductoPorId(
                detalle.id_producto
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
                detalle.id_producto,
                nuevoStock
            );


            if (errorActualizarStock) {

                console.error(
                    "Error al actualizar el stock:",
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
                error: error.message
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
                error: error.message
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


        // Si es cliente, solamente puede
        // consultar sus propios pedidos

        if (
            usuario.rol === "cliente" &&
            pedido.id_usuario !== usuario.id_usuario
        ) {

            return res.status(403).json({
                error:
                    "No tienes permiso para consultar este pedido"
            });

        }


        // Si el rol no es administrativo
        // y tampoco es cliente autorizado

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
        // OBTENER DETALLES DEL PEDIDO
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
        // AGREGAR ADICIONALES A CADA DETALLE
        // ======================================

        const detallesConAdicionales = [];


        for (const detalle of detalles) {

            const {
                data: adicionales,
                error: errorAdicionales
            } = await obtenerAdicionalesPorDetalle(
                detalle.id_detalle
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

        const id_usuario =
            req.usuario.id_usuario;


        const {
            data,
            error
        } = await obtenerPedidosPorUsuario(
            id_usuario
        );


        if (error) {

            return res.status(500).json({
                error: error.message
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


        // ======================================
        // ESTADOS PERMITIDOS
        // ======================================

        const estadosPermitidos = [
            "preparando",
            "en_camino",
            "entregado",
            "cancelado"
        ];


        // Validar estado
        if (
            !estadosPermitidos.includes(estado)
        ) {

            return res.status(400).json({
                error:
                    "Estado de pedido no válido"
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
            estado
        );


        if (error) {

            return res.status(400).json({
                error:
                    error.message
            });

        }


        if (!data) {

            return res.status(404).json({
                error:
                    "Pedido no encontrado"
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

};