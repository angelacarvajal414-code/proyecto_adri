import test from "node:test";
import assert from "node:assert/strict";

import { obtenerTodasLasFilas } from "../models/supabase-pagination.js";

test("obtiene todas las filas cruzando el límite de una página", async () => {
    const filas = Array.from({ length: 1001 }, (_, id) => ({ id }));
    const rangos = [];
    const resultado = await obtenerTodasLasFilas(() => ({
        range: async (desde, hasta) => {
            rangos.push([desde, hasta]);
            return { data: filas.slice(desde, hasta + 1), error: null };
        }
    }));

    assert.equal(resultado.data.length, filas.length);
    assert.deepEqual(rangos, [[0, 999], [1000, 1999]]);
});

test("propaga errores de Supabase sin devolver resultados parciales", async () => {
    const error = { message: "falló la consulta" };
    const resultado = await obtenerTodasLasFilas(() => ({
        range: async () => ({ data: [{ id: 1 }], error })
    }));

    assert.equal(resultado.data, null);
    assert.equal(resultado.error, error);
});
