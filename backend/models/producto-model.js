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
// OBTENER PRODUCTOS DE INVENTARIO (INSUMOS)
// ==========================================
// Solo productos que NO están en la tabla menu
// (carnes, aseo, insumos del negocio, etc.).
// Los platos/bebidas a la venta se gestionan en
// "Gestión de productos" / menú.
export const obtenerProductosInventario = async () => {
    const { data: productos, error: errorProductos } = await supabase
        .from("productos")
        .select("*")
        .order("fecha_registro", { ascending: false });

    if (errorProductos) return { data: null, error: errorProductos };

    const { data: menus, error: errorMenus } = await supabase
        .from("menu")
        .select("producto_id");

    if (errorMenus) {
        return { data: null, error: errorMenus };
    }

    const idsEnMenu = new Set(
        (menus || []).map((item) => String(item.producto_id))
    );

    const insumos = (productos || [])
        .filter((producto) => !idsEnMenu.has(String(producto.id_producto)))
        .map((producto) => ({
            ...producto,
            en_menu: false
        }));

    return { data: insumos, error: null };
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
