//variables de entorno
import "dotenv/config";
import { createClient } from "@supabase/supabase-js";


//creacion de conexion a supabase
const supabaseUrl = process.env.SUPABASE_URL;
const supabaseKey =
    process.env.SUPABASE_SERVICE_ROLE_KEY?.trim() ||
    process.env.SUPABASE_KEY?.trim();

const isServiceRoleKey = (key) => {
    if (key?.startsWith("sb_secret_")) {
        return true;
    }

    try {
        const payload = JSON.parse(
            Buffer.from(key.split(".")[1], "base64url").toString("utf8")
        );
        return payload.role === "service_role";
    } catch {
        return false;
    }
};

if (!supabaseUrl || !supabaseKey) {
    console.error(
        "❌ error: SUPABASE_URL y una clave de servidor SUPABASE_SERVICE_ROLE_KEY son requeridas"
    );
    process.exit(1);
}

if (!isServiceRoleKey(supabaseKey)) {
    console.error(
        "❌ error: Supabase requiere una clave secreta de servidor (sb_secret_ o rol service_role); las claves publishable/anon no pueden escribir registros pendientes"
    );
    process.exit(1);
}
//conexion a supabase
export const supabase = createClient(supabaseUrl, supabaseKey);
export const conectaDB=()=>{
    console.log("✅ conexion a Supabase establecida correctamente");
};