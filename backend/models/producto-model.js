import { supabase } from "../config/supabase.js";
import { obtenerTodasLasFilas } from "./supabase-pagination.js";

// ==========================================
// CREAR PRODUCTO
// ==========================================
export const crearProducto = async (producto) => {
    const { data, error } = await supabase
        .from("productos")
        .insert(producto)
        .select("*");
    return { data, error };
};

// ==========================================
// OBTENER TODOS LOS PRODUCTOS
// ==========================================
export const obtenerProductos = async () => {
    return obtenerTodasLasFilas(() =>
        supabase
            .from("productos")
            .select("*")
            .order("fecha_registro", { ascending: false })
            .order("id_producto", { ascending: true })
    );
};

// ==========================================
// OBTENER PRODUCTOS DE INVENTARIO (INSUMOS)
// ==========================================
// Insumos identificados explícitamente, independientemente de que exista
// una relación de menú antigua o incorrecta.
export const obtenerProductosInventario = async () => {
    const { data: productos, error: errorProductos } =
        await obtenerTodasLasFilas(() =>
            supabase
                .from("productos")
                .select("*")
                .eq("es_insumo", true)
                .order("fecha_registro", { ascending: false })
                .order("id_producto", { ascending: true })
        );

    if (errorProductos) return { data: null, error: errorProductos };

    return { data: productos || [], error: null };
};

// ==========================================
// OBTENER PRODUCTO POR ID
// ==========================================
export const obtenerProductoPorId = async (id_producto) => {
    const { data, error } = await supabase
        .from("productos")
        .select("*")
        .eq("id_producto", id_producto)
        .maybeSingle();
    return { data, error };
};

// ==========================================
// ACTUALIZAR PRODUCTO (CAMPOS DINÁMICOS)
// ==========================================
export const actualizarProducto = async (id_producto, updatedFields) => {
    const { data, error } = await supabase
        .from("productos")
        .update({
            ...updatedFields,
            fecha_actualizacion: new Date().toISOString()
        })
        .eq("id_producto", id_producto)
        .select("*")
        .maybeSingle();
    return { data, error };
};

// ==========================================
// ELIMINAR PRODUCTO
// ==========================================
export const eliminarProducto = async (id_producto) => {
    const { data, error } = await supabase
        .from("productos")
        .delete()
        .eq("id_producto", id_producto)
        .select("*")
        .maybeSingle();
    return { data, error };
};

// ==========================================
// ACTUALIZAR STOCK ESPECÍFICO
// ==========================================
export const actualizarStock = async (id_producto, nuevoStock) => {
    const { data, error } = await supabase
        .from("productos")
        .update({
            stock: nuevoStock,
            fecha_actualizacion: new Date().toISOString()
        })
        .eq("id_producto", id_producto)
        .select("*")
        .maybeSingle();
    return { data, error };
};

// ==========================================
// OBTENER PRODUCTOS DISPONIBLES (CON STOCK > 0)
// ==========================================
export const obtenerProductosDisponibles = async () => {
    return obtenerTodasLasFilas(() =>
        supabase
            .from("productos")
            .select("id_producto, nombre, descripcion, precio, imagen, stock, disponibilidad, es_insumo")
            .eq("es_insumo", false)
            .eq("disponibilidad", true)
            .gt("stock", 0)
            .order("nombre", { ascending: true })
            .order("id_producto", { ascending: true })
    );
};
