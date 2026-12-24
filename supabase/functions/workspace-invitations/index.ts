import { createClient } from "npm:@supabase/supabase-js@2";

const APP_URL = "https://akopijka.github.io/PresDessk/";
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
function randomToken() {
  const bytes = crypto.getRandomValues(new Uint8Array(32));
  return Array.from(bytes, (b) => b.toString(16).padStart(2, "0")).join("");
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

    const admin = createClient(supabaseUrl, serviceKey, { auth: { autoRefreshToken: false, persistSession: false, detectSessionInUrl: false } });
    const body = await req.json().catch(() => null);
    if (!body || typeof body !== "object") return response({ error: "Invalid request body" }, 400);
    const action = String(body.action ?? "");
    const workspaceId = String(body.workspace_id ?? "");
    if (!/^[0-9a-f-]{36}$/i.test(workspaceId)) return response({ error: "Invalid workspace" }, 400);

    const { data: membership, error: membershipError } = await admin.from("workspace_members")
      .select("role").eq("workspace_id", workspaceId).eq("user_id", user.id).maybeSingle();
    if (membershipError) throw membershipError;
    if (!membership || !["owner", "admin"].includes(membership.role)) return response({ error: "You cannot manage invitations in this workspace" }, 403);

    if (action === "list") {
      const { data, error } = await admin.from("workspace_invitations")
        .select("id,email,role,expires_at,accepted_at,revoked_at,created_at")
        .eq("workspace_id", workspaceId).order("created_at", { ascending: false }).limit(100);
      if (error) throw error;
      return response({ invitations: data ?? [] });
    }

    if (action === "revoke") {
      const invitationId = String(body.invitation_id ?? "");
      if (!/^[0-9a-f-]{36}$/i.test(invitationId)) return response({ error: "Invalid invitation" }, 400);
      const { data, error } = await admin.from("workspace_invitations")
        .update({ revoked_at: new Date().toISOString() }).eq("id", invitationId).eq("workspace_id", workspaceId)
        .is("accepted_at", null).is("revoked_at", null).select("id").maybeSingle();
      if (error) throw error;
      if (!data) return response({ error: "Invitation is no longer pending" }, 409);
      return response({ revoked: true });
    }

    if (action !== "create") return response({ error: "Unsupported action" }, 400);
    const email = String(body.email ?? "").trim().toLowerCase();
    const role = String(body.role ?? "");
    if (email.length > 320 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return response({ error: "Enter a valid email address" }, 400);
    if (!["admin", "editor", "photographer", "commentator", "viewer"].includes(role)) return response({ error: "Invalid invitation role" }, 400);
    if (membership.role === "admin" && role === "admin") return response({ error: "Admins cannot invite another admin" }, 403);

    const token = randomToken();
    const tokenHash = await sha256(token);
    const expiresAt = new Date(Date.now() + 24 * 60 * 60 * 1000).toISOString();
    const { error: revokeError } = await admin.from("workspace_invitations")
      .update({ revoked_at: new Date().toISOString() }).eq("workspace_id", workspaceId).eq("email", email)
      .is("accepted_at", null).is("revoked_at", null);
    if (revokeError) throw revokeError;

    const { error: insertError } = await admin.from("workspace_invitations").insert({
      workspace_id: workspaceId, email, role, token_hash: tokenHash, invited_by: user.id, expires_at: expiresAt,
    });
    if (insertError) throw insertError;

    const redirect = new URL(APP_URL);
    redirect.searchParams.set("invite", token);
    const mailClient = createClient(supabaseUrl, anonKey, {
      auth: { autoRefreshToken: false, persistSession: false, detectSessionInUrl: false, flowType: "implicit" },
    });
    const { error: mailError } = await mailClient.auth.signInWithOtp({
      email, options: { shouldCreateUser: true, emailRedirectTo: redirect.toString() },
    });
    if (mailError) {
      await admin.from("workspace_invitations").update({ revoked_at: new Date().toISOString() }).eq("token_hash", tokenHash);
      return response({ error: "The email could not be sent. Check Supabase SMTP and Auth email settings." }, 502);
    }
    return response({ sent: true, expires_at: expiresAt });
  } catch (error) {
    console.error("workspace-invitations failed", error);
    return response({ error: "Invitation service temporarily unavailable" }, 500);
  }
});
