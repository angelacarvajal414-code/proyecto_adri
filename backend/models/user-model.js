import { supabase } from "../config/supabase.js";

// ==========================================
// CREAR USUARIO
// ==========================================

export const crearUsuario = async (
    nombre,
    correo,
    telefono,
    contrasena,
    rol,
    codigoVerificacion,
    codigoVerificacionExpiracion
) => {
    const {
        data,
        error
    } = await supabase
        .from("usuarios")
        .insert({
            nombre,
            correo,
            telefono,
            contraseña:
                contrasena,
            rol,
            isVerified:
                false,
            codigoVerificacion,
            codigoVerificacionExpiracion
        })
        .select("*")
        .single();

    return {
        data,
        error
    };
};

// ==========================================
// OBTENER TODOS LOS USUARIOS
// ==========================================

export const obtenerUsuarios = async () => {

    const {

        data,
        error

    } = await supabase

        .from("usuarios")

        .select("*");


    return {

        data,

        error

    };

};

// ==========================================
// OBTENER USUARIO POR ID
// ==========================================

export const obtenerUsuarioPorId = async (
    id
) => {

    const {

        data,
        error

    } = await supabase

        .from("usuarios")

        .select("*")

        .eq(
            "id",
            id
        )

        .maybeSingle();


    return {

        data,

        error

    };

};


// ==========================================
// BUSCAR USUARIO POR CORREO
// ==========================================

export const obtenerUsuarioPorCorreo = async (
    correo
) => {

    const {

        data,
        error

    } = await supabase

        .from("usuarios")

        .select("*")

        .eq(
            "correo",
            correo
        )

        .maybeSingle();


    return {

        data,

        error

    };

};


// ==========================================
// ACTUALIZAR USUARIO
// ==========================================

export const actualizarUsuario = async (

    id,
    updatedFields

) => {

    const {

        data,
        error

    } = await supabase

        .from("usuarios")

        .update(
            updatedFields
        )

        .eq(
            "id",
            id
        )

        .select("*")

        .maybeSingle();


    return {

        data,

        error

    };

};

// ==========================================
// DESACTIVAR USUARIO
// ==========================================

export const desactivarUsuario = async (id) => {
    const {
        data,
        error
    } = await supabase
        .from("usuarios")
        .update({ estado: false })
        .eq("id", id)
        .select("*")
        .maybeSingle();

    return {
        data,
        error
    };
};