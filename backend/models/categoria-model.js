import { supabase } from "../config/supabase.js";


// ==========================================
// CREAR CATEGORÍA
// ==========================================

export const crearCategoria = async (categoria) => {

    const { data, error } = await supabase
        .from("categorias")
        .insert(categoria)
        .select("*")
        .single();

    return { data, error };
};


// ==========================================
// OBTENER TODAS LAS CATEGORÍAS
// ==========================================

export const obtenerCategorias = async () => {

    const { data, error } = await supabase
        .from("categorias")
        .select("*")
        .order("id", {
            ascending: true
        });

    return { data, error };
};


// ==========================================
// OBTENER CATEGORÍA POR ID
// ==========================================

export const obtenerCategoriaPorId = async (id) => {

    const { data, error } = await supabase
        .from("categorias")
        .select("*")
        .eq("id", id)
        .maybeSingle();

    return { data, error };
};


// ==========================================
// ACTUALIZAR CATEGORÍA
// ==========================================

export const actualizarCategoria = async (
    id,
    updatedFields
) => {

    const { data, error } = await supabase
        .from("categorias")
        .update(updatedFields)
        .eq("id", id)
        .select("*")
        .maybeSingle();

    return { data, error };
};


// ==========================================
// ELIMINAR CATEGORÍA
// ==========================================

export const eliminarCategoria = async (id) => {

    const { data, error } = await supabase
        .from("categorias")
        .delete()
        .eq("id", id)
        .select("*")
        .maybeSingle();

    return { data, error };
};