import { supabase } from "../config/supabase.js";


// ==========================================
// CREAR CÓDIGO DE RECUPERACIÓN
// ==========================================

export const crearCodigoRecuperacion = async (
    id_usuario,
    codigo
) => {

    const fechaExpiracion =
        new Date(
            Date.now() + 15 * 60 * 1000
        );


    const {
        data,
        error
    } = await supabase

        .from("recuperacion_password")

        .insert({

            id_usuario,

            codigo:

                String(codigo),

            fecha_expiracion:
                fechaExpiracion.toISOString(),

            usado:
                false

        })

        .select("*")

        .single();


    return {

        data,

        error

    };

};


// ==========================================
// OBTENER CÓDIGO VÁLIDO
// ==========================================

export const obtenerCodigoValido = async (
    id_usuario,
    codigo
) => {

    const codigoBuscado =
        String(codigo);


    const {
        data,
        error
    } = await supabase

        .from("recuperacion_password")

        .select("*")

        .eq(
            "id_usuario",
            id_usuario
        );


    if (error) {

        return {

            data: null,

            error

        };

    }


    const codigoRecord =
        (data || []).find(
            (registro) => {

                const codigoBD =
                    String(
                        registro.codigo ?? ""
                    );


                const expirado =
                    new Date(
                        registro.fecha_expiracion
                    ) <= new Date();


                return (

                    !registro.usado &&

                    codigoBD ===
                        codigoBuscado &&

                    !expirado

                );

            }
        );


    return {

        data:
            codigoRecord ?? null,

        error:
            null

    };

};


// ==========================================
// MARCAR CÓDIGO COMO USADO
// ==========================================

export const marcarComoUsado = async (
    id_recuperacion
) => {

    const {
        data,
        error
    } = await supabase

        .from("recuperacion_password")

        .update({

            usado: true

        })

        .eq(
            "id_recuperacion",
            id_recuperacion
        )

        .select("*")

        .maybeSingle();


    return {

        data,

        error

    };

};