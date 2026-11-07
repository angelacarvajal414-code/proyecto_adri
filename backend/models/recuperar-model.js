import { supabase } from "../config/supabase.js";


// ==========================================
// CREAR CÓDIGO DE RECUPERACIÓN
// ==========================================

export const crearCodigoRecuperacion = async (
    usuario_id,
    codigo
) => {

    const expires_at =
        new Date(
            Date.now() + 15 * 60 * 1000
        );


    const {
        data,
        error
    } = await supabase

        .from("recovery_codes")

        .insert({

            usuario_id: String(usuario_id),

            codigo:
                String(codigo),

            expires_at:
                expires_at.toISOString(),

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
    usuario_id,
    codigo
) => {

    const codigoBuscado =
        String(codigo);


    const {
        data,
        error
    } = await supabase

        .from("recovery_codes")

        .select("*")

        .eq(
            "usuario_id",
            String(usuario_id)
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
                        registro.expires_at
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
    id
) => {

    const {
        data,
        error
    } = await supabase

        .from("recovery_codes")

        .update({

            usado:
                true

        })

        .eq(
            "id_recuperacion",
            id
        )
        .eq(
            "usado",
            false
        )
        .select("*")

        .maybeSingle();


    return {

        data,

        error

    };

};