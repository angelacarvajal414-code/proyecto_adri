ALTER TABLE public.productos
    ADD COLUMN IF NOT EXISTS es_insumo boolean NOT NULL DEFAULT false;

UPDATE public.productos AS p
SET es_insumo = true
FROM public.categorias AS c
WHERE p.categoria_id = c.id
  AND lower(btrim(c.tipo)) = 'insumos';
