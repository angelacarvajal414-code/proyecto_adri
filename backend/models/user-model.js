import { randomUUID } from "node:crypto";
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
    codigoverificacion,
    codigoVerificacionExpiracion,
    isverified = false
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
            isverified,
            codigoverificacion,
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

        .select("*")

        .is("deleted_at", null);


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

        .is("deleted_at", null)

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
    const correoNormalizado = correo.trim().toLowerCase();

    const {

        data,
        error

    } = await supabase

        .from("usuarios")

        .select("*")

        .eq(
            "correo",
            correoNormalizado
        )

        .is("deleted_at", null)

        .maybeSingle();


    return {

        data,

        error

    };

};

export const obtenerUsuarioActivoPorId = async (id) => {
    const { data, error } = await supabase
        .from("usuarios")
        .select("id")
        .eq("id", id)
        .is("deleted_at", null)
        .maybeSingle();

    return {
        data,
        error
    };
};


// ==========================================
// CREAR USUARIO AUTENTICADO CON GOOGLE
// ==========================================

export const crearUsuarioGoogle = async ({
    nombre,
    correo,
    googleId,
    avatar = null,
    rol = "cliente"
}) => {
    const {
        data,
        error
    } = await supabase
        .from("usuarios")
        .insert({
            nombre,
            correo,
            contraseña: null,
            rol,
            isverified: true,
            googleId,
            avatar,
            codigoverificacion: null,
            codigoVerificacionExpiracion: null
        })
        .select("id, nombre, correo, rol, avatar")
        .single();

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

        .is("deleted_at", null)

        .select("*")

        .maybeSingle();


    return {

        data,

        error

    };

};

// ==========================================
// ELIMINAR USUARIO
// ==========================================

export const eliminarUsuario = async (id) => {
    const {
        data,
        error
    } = await supabase
        .from("usuarios")
        .update({
            nombre: "Cuenta eliminada",
            correo: `eliminado-${randomUUID()}@cuenta.invalid`,
            telefono: null,
            contraseña: null,
            rol: "cliente",
            isverified: false,
            codigoverificacion: null,
            codigoVerificacionExpiracion: null,
            googleId: null,
            avatar: null,
            deleted_at: new Date().toISOString()
        })
        .eq("id", id)
        .is("deleted_at", null)
        .select("id")
        .maybeSingle();

    return {
        data,
        error
    };
};