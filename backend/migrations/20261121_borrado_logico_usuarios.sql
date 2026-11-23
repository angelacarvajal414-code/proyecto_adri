ALTER TABLE public.usuarios
    ADD COLUMN IF NOT EXISTS deleted_at timestamptz;

NOTIFY pgrst, 'reload schema';
