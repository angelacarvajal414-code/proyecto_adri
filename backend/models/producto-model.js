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
// OBTENER PRODUCTOS DE INVENTARIO (ADMIN)
// ==========================================
// Antes: solo productos que NO estaban en la tabla menu.
// Problema: si todos los platos ya están en el menú, /inventario
// devolvía [] y la pantalla quedaba vacía (aunque hubiera stock).
// Ahora: devuelve todos los productos para gestionar stock.
// Los artículos nuevos de inventario (disponibilidad false) siguen
// apareciendo aquí aunque no estén en el menú.
export const obtenerProductosInventario = async () => {
    const { data: productos, error: errorProductos } = await supabase
        .from("productos")
        .select("*")
        .order("fecha_registro", { ascending: false });

    if (errorProductos) return { data: null, error: errorProductos };

    // Marcamos si cada producto está en el menú (útil para la UI)
    const { data: menus, error: errorMenus } = await supabase
        .from("menu")
        .select("producto_id");

    if (errorMenus) {
        // Si falla el menú, igual devolvemos productos sin el flag
        return { data: productos || [], error: null };
    }

    const idsEnMenu = new Set(
        (menus || []).map((item) => String(item.producto_id))
    );

    const conFlag = (productos || []).map((producto) => ({
        ...producto,
        en_menu: idsEnMenu.has(String(producto.id_producto))
    }));

    return { data: conFlag, error: null };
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