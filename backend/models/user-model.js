import { supabase } from "../config/supabase.js";

// Crear usuario
export const crearUsuario = async (usuario) => {

    const { data, error } = await supabase
        .from("usuarios")
        .insert(usuario)
        .select("*");

    return { data, error };
};


// Obtener todos los usuarios
export const obtenerUsuarios = async () => {

    const { data, error } = await supabase
        .from("usuarios")
        .select("*");

    return { data, error };
};


// Obtener usuario por ID
export const obtenerUsuarioPorId = async (id_usuario) => {

    const { data, error } = await supabase
        .from("usuarios")
        .select("*")
        .eq("id_usuario", id_usuario)
        .maybeSingle();

    return { data, error };
};


// Buscar usuario por correo
export const obtenerUsuarioPorCorreo = async (correo) => {

    const { data, error } = await supabase
        .from("usuarios")
        .select("*")
        .eq("correo", correo)
        .maybeSingle();

    return { data, error };
};


// Actualizar usuario
export const actualizarUsuario = async (id_usuario, updatedFields) => {

    const { data, error } = await supabase
        .from("usuarios")
        .update(updatedFields)
        .eq("id_usuario", id_usuario)
        .select("*")
        .maybeSingle();

    return { data, error };
};


// Desactivar usuario
export const desactivarUsuario = async (id_usuario) => {

    const { data, error } = await supabase
        .from("usuarios")
        .update({
            estado: false
        })
        .eq("id_usuario", id_usuario)
        .select("*")
        .maybeSingle();

    return { data, error };
};