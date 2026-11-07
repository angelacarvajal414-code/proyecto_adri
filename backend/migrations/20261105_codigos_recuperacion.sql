CREATE TABLE IF NOT EXISTS public.recovery_codes (
    id_recuperacion bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    usuario_id text NOT NULL,
    codigo text NOT NULL,
    expires_at timestamptz NOT NULL,
    usado boolean NOT NULL DEFAULT false
);

CREATE INDEX IF NOT EXISTS recovery_codes_usuario_expiracion_idx
    ON public.recovery_codes (usuario_id, expires_at);

ALTER TABLE public.recovery_codes ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.recovery_codes
    FROM PUBLIC, anon, authenticated;
GRANT ALL ON TABLE public.recovery_codes TO service_role;

NOTIFY pgrst, 'reload schema';
