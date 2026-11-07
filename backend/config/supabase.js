//variables de entorno
import "dotenv/config";
import { createClient } from "@supabase/supabase-js";


//creacion de conexion a supabase
const supabaseUrl = process.env.SUPABASE_URL;
const supabaseServerKey =
    process.env.SUPABASE_SERVICE_ROLE_KEY?.trim() ||
    process.env.SUPABASE_KEY?.trim();

const isServiceRoleKey = (key) => {
    if (!key) {
        return false;
    }

    if (key.startsWith("sb_secret_")) {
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

if (!supabaseUrl) {
    console.error("❌ Falta SUPABASE_URL en backend/.env.");
    process.exit(1);
}

if (!supabaseServerKey) {
    console.error(
        "❌ Falta SUPABASE_SERVICE_ROLE_KEY en backend/.env. " +
        "Obtenla en Supabase > Project Settings > API Keys > Secret keys. " +
        "No uses la clave publishable/anon ni la pongas en Flutter."
    );
    process.exit(1);
}

if (!isServiceRoleKey(supabaseServerKey)) {
    console.error(
        "❌ SUPABASE_SERVICE_ROLE_KEY no es una clave de servidor válida. " +
        "Usa una Secret key (sb_secret_...) o una clave heredada con rol service_role; " +
        "las claves publishable/anon no sirven para el backend."
    );
    process.exit(1);
}
//conexion a Supabase
export const supabase = createClient(supabaseUrl, supabaseServerKey);
export const conectaDB = () => {
    console.log("✅ conexion a Supabase establecida correctamente");
};