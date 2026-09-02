import { supabase } from "../config/supabase.js";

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
    const { data, error } = await supabase
        .from("productos")
        .select("*")
        .order("fecha_registro", {
            ascending: false
        });
    return { data, error };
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
    const { data, error } = await supabase
        .from("productos")
        .select("id_producto, nombre, descripcion, precio, imagen, stock, disponibilidad")
        .eq("disponibilidad", true)
        .gt("stock", 0)
        .order("nombre", {
            ascending: true
        });

    return { data, error };
};