import { createClient } from "npm:@supabase/supabase-js@2";

const ALLOWED_ORIGIN = "https://akopijka.github.io";
const corsHeaders = {
  "Access-Control-Allow-Origin": ALLOWED_ORIGIN,
  "Access-Control-Allow-Headers": "authorization, apikey, content-type, x-client-info",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Vary": "Origin",
};
function response(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), { status, headers: { ...corsHeaders, "Content-Type": "application/json" } });
}
function getEnv(name: string, fallback?: string) {
  const value = Deno.env.get(name) ?? fallback;
  if (!value) throw new Error(`Missing server environment variable: ${name}`);
  return value;
}
async function sha256(value: string) {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(value));
  return Array.from(new Uint8Array(digest), (b) => b.toString(16).padStart(2, "0")).join("");
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return response({ error: "Method not allowed" }, 405);
  if (req.headers.get("origin") !== ALLOWED_ORIGIN) return response({ error: "Origin not allowed" }, 403);
  try {
    const supabaseUrl = getEnv("SUPABASE_URL");
    const anonKey = getEnv("SUPABASE_ANON_KEY");
    const serviceKey = getEnv("SUPABASE_SERVICE_ROLE_KEY", Deno.env.get("SUPABASE_SECRET_KEY"));
    const authorization = req.headers.get("Authorization");
    if (!authorization?.startsWith("Bearer ")) return response({ error: "Authentication required" }, 401);

    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authorization } },
      auth: { autoRefreshToken: false, persistSession: false, detectSessionInUrl: false },
    });
    const { data: userData, error: userError } = await userClient.auth.getUser();
    const user = userData.user;
    if (userError || !user?.id || !user.email || !user.email_confirmed_at) return response({ error: "A verified account is required" }, 401);

    const body = await req.json().catch(() => null);
    const token = String(body?.token ?? "");
    if (!/^[0-9a-f]{64}$/.test(token)) return response({ error: "Invalid invitation token" }, 400);
    const admin = createClient(supabaseUrl, serviceKey, { auth: { autoRefreshToken: false, persistSession: false, detectSessionInUrl: false } });
    const { data, error } = await admin.rpc("accept_workspace_invitation", {
      _token_hash: await sha256(token), _user_id: user.id, _email: user.email,
    });
    if (error) {
      const message = error.message || "";
      return response({ error: message || "Invitation could not be accepted" }, /email does not match/i.test(message) ? 403 : 400);
    }
    return response({ invitation: data });
  } catch (error) {
    console.error("accept-workspace-invitation failed", error);
    return response({ error: "Invitation service temporarily unavailable" }, 500);
  }
});
