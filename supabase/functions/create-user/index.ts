import { serve } from "https://deno.land/std@0.190.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.45.0";

const corsHeaders = { "Access-Control-Allow-Origin": "*", "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type" };
serve(async (req) => {
  if (req.method === "OPTIONS") return new Response(null, { headers: corsHeaders });
  try {
    const admin = createClient(Deno.env.get("SUPABASE_URL") ?? "", Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "");
    const token = req.headers.get("Authorization")?.replace("Bearer ", "") ?? "";
    const { data: { user } } = await admin.auth.getUser(token);
    const { data: requester } = user ? await admin.from("profiles").select("role").eq("id", user.id).single() : { data: null };
    if (!user || requester?.role !== "admin") throw new Error("Seul un administrateur peut créer un compte.");
    const { email, password, first_name, last_name, role, specialite } = await req.json();
    if (!email || !password || !first_name || !last_name || !role) throw new Error("Informations du compte incomplètes.");
    const isStrongPassword = typeof password === "string"
      && password.length >= 12
      && /[a-z]/.test(password)
      && /[A-Z]/.test(password)
      && /\d/.test(password)
      && /[^A-Za-z0-9]/.test(password);
    if (!isStrongPassword) throw new Error("Le mot de passe doit comporter au moins 12 caractères, une majuscule, une minuscule, un chiffre et un symbole.");
    const allowedRoles = ["admin", "technicien_biomedical", "gestionnaire_stock", "secretaire", "demo"];
    if (!allowedRoles.includes(role)) throw new Error("Rôle utilisateur invalide.");

    // The profile trigger reads these metadata when the auth account is created.
    // Providing them here prevents it from falling back to its default role.
    const { data, error } = await admin.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: { first_name, last_name, role, specialite: specialite || "Non défini" },
    });
    if (error || !data.user) throw error ?? new Error("Création du compte impossible.");
    const { error: profileError } = await admin.from("profiles").update({ first_name, last_name, email, role, specialite: specialite || "Non défini" }).eq("id", data.user.id);
    if (profileError) {
      await admin.auth.admin.deleteUser(data.user.id);
      throw profileError;
    }
    return new Response(JSON.stringify({ success: true, userId: data.user.id }), { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } });
  } catch (error: any) {
    return new Response(JSON.stringify({ error: error.message }), { status: 400, headers: { ...corsHeaders, "Content-Type": "application/json" } });
  }
});
