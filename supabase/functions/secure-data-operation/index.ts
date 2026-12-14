import { serve } from "https://deno.land/std@0.190.0/http/server.ts"
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response(null, { headers: corsHeaders })
  }

  // This placeholder previously exposed a service-role query without an
  // authorization check. Keep the endpoint inert until it has a narrowly
  // defined, authenticated use case.
  return new Response(JSON.stringify({ error: 'Endpoint disabled' }), {
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    status: 404,
  })
})
