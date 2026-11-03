CREATE TABLE IF NOT EXISTS public.reportes_retraso (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id text NOT NULL,
    user_id text NOT NULL,
    user_name text NOT NULL,
    reason text NOT NULL,
    created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS reportes_retraso_order_id_idx
    ON public.reportes_retraso (order_id);

CREATE INDEX IF NOT EXISTS reportes_retraso_user_id_idx
    ON public.reportes_retraso (user_id);

ALTER TABLE public.reportes_retraso ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.reportes_retraso FROM PUBLIC, anon, authenticated;
GRANT ALL ON TABLE public.reportes_retraso TO service_role;
GRANT USAGE, SELECT ON SEQUENCE public.reportes_retraso_id_seq TO service_role;
