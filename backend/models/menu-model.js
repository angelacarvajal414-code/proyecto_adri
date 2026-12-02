import { supabase } from "../config/supabase.js";
import { obtenerTodasLasFilas } from "./supabase-pagination.js";

const PRODUCTO_SELECT = `
    id_producto,
    nombre,
    descripcion,
    precio,
    imagen,
    stock,
    disponibilidad,
    es_insumo,
    categoria_id
`;

// ==========================================
// CREAR ELEMENTO DEL MENÚ
// ==========================================
export const crearMenu = async (menu) => {
    const { data, error } = await supabase
        .from("menu")
        .insert(menu)
        .select(`
            id,
            producto_id,
            categoria_id,
            disponible,
            productos (
                ${PRODUCTO_SELECT}
            )
        `)
        .single();

    return { data, error };
};

// ==========================================
// OBTENER TODOS LOS ELEMENTOS DEL MENÚ
// ==========================================
export const obtenerMenus = async () => {
    return obtenerTodasLasFilas(() =>
        supabase
            .from("menu")
            .select(`
                id,
                producto_id,
                categoria_id,
                disponible,
                productos!inner (
                    ${PRODUCTO_SELECT}
                )
            `)
            .eq("productos.es_insumo", false)
            .order("id", { ascending: true })
    );
};

// ==========================================
// OBTENER ELEMENTO DEL MENÚ POR ID
// ==========================================
export const obtenerMenuPorId = async (id) => {
    const { data, error } = await supabase
        .from("menu")
        .select(`
            id,
            producto_id,
            categoria_id,
            disponible,
            productos (
                ${PRODUCTO_SELECT}
            )
        `)
        .eq("id", id)
        .maybeSingle();

    return { data, error };
};

// ==========================================
// ACTUALIZAR ELEMENTO DEL MENÚ
// ==========================================
export const actualizarMenu = async (id, updatedFields) => {
    const { data, error } = await supabase
        .from("menu")
        .update(updatedFields)
        .eq("id", id)
        .select(`
            id,
            producto_id,
            categoria_id,
            disponible,
            productos (
                ${PRODUCTO_SELECT}
            )
        `)
        .maybeSingle();

    return { data, error };
};

// ==========================================
// ELIMINAR ELEMENTO DEL MENÚ
// ==========================================
export const eliminarMenu = async (id) => {
    const { data, error } = await supabase
        .from("menu")
        .delete()
        .eq("id", id)
        .select("*")
        .maybeSingle();

    return { data, error };
};

// ==========================================
// OBTENER MENÚ DISPONIBLE
// ==========================================
export const obtenerMenuDisponible = async () => {
    return obtenerTodasLasFilas(() =>
        supabase
            .from("menu")
            .select(`
                id,
                producto_id,
                categoria_id,
                disponible,
                productos!inner (
                    ${PRODUCTO_SELECT}
                )
            `)
            .eq("disponible", true)
            .eq("productos.es_insumo", false)
            .eq("productos.disponibilidad", true)
            .gt("productos.stock", 0)
            .order("id", { ascending: true })
    );
};
