CREATE TABLE IF NOT EXISTS public.registros_pendientes (
    correo text PRIMARY KEY,
    nombre text NOT NULL,
    telefono text,
    contraseña text NOT NULL,
    rol text NOT NULL DEFAULT 'cliente',
    codigoverificacion text NOT NULL,
    "codigoVerificacionExpiracion" timestamptz NOT NULL
);

ALTER TABLE public.registros_pendientes ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.registros_pendientes FROM PUBLIC, anon, authenticated;
GRANT ALL ON TABLE public.registros_pendientes TO service_role;

CREATE OR REPLACE FUNCTION public.verificar_registro_pendiente(
    p_correo text,
    p_codigo text
)
RETURNS text
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    registro public.registros_pendientes%ROWTYPE;
BEGIN
    SELECT *
    INTO registro
    FROM public.registros_pendientes
    WHERE correo = lower(trim(p_correo))
    FOR UPDATE;

    IF NOT FOUND THEN
        RETURN 'no_encontrado';
    END IF;

    IF registro.codigoverificacion <> trim(p_codigo) THEN
        RETURN 'codigo_incorrecto';
    END IF;

    IF registro."codigoVerificacionExpiracion" <= now() THEN
        RETURN 'codigo_expirado';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.usuarios
        WHERE correo = registro.correo
    ) THEN
        DELETE FROM public.registros_pendientes
        WHERE correo = registro.correo;
        RETURN 'correo_registrado';
    END IF;

    INSERT INTO public.usuarios (
        nombre,
        correo,
        telefono,
        contraseña,
        rol,
        isverified,
        codigoverificacion,
        "codigoVerificacionExpiracion"
    )
    VALUES (
        registro.nombre,
        registro.correo,
        registro.telefono,
        registro.contraseña,
        registro.rol,
        true,
        NULL,
        NULL
    );

    DELETE FROM public.registros_pendientes
    WHERE correo = registro.correo;

    RETURN 'verificado';
EXCEPTION
    WHEN unique_violation THEN
        IF EXISTS (
            SELECT 1
            FROM public.usuarios
            WHERE correo = lower(trim(p_correo))
        ) THEN
            RETURN 'correo_registrado';
        END IF;

        RAISE;
END;
$$;

REVOKE ALL ON FUNCTION public.verificar_registro_pendiente(text, text)
    FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.verificar_registro_pendiente(text, text)
    TO service_role;

NOTIFY pgrst, 'reload schema';
