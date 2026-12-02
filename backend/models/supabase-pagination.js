const PAGE_SIZE = 1000;

export const obtenerTodasLasFilas = async (crearConsulta) => {
    const filas = [];

    for (let desde = 0; ; desde += PAGE_SIZE) {
        const { data, error } = await crearConsulta()
            .range(desde, desde + PAGE_SIZE - 1);
        if (error) return { data: null, error };

        const pagina = data || [];
        filas.push(...pagina);
        if (pagina.length < PAGE_SIZE) return { data: filas, error: null };
    }
};
