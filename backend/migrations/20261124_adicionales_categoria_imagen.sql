ALTER TABLE public.adicionales
    ADD COLUMN IF NOT EXISTS categoria_id bigint REFERENCES public.categorias(id),
    ADD COLUMN IF NOT EXISTS descripcion text,
    ADD COLUMN IF NOT EXISTS stock integer NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS imagen text;
