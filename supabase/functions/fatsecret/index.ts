import { serve } from "https://deno.land/std@0.224.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
};

let cachedToken: string | null = null;
let tokenExpiry = 0;

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const { action, query, foodId } = await req.json();

    if (action === "search") {
      if (!query || typeof query !== "string") {
        return errorResponse("query is required", 400);
      }

      const data = await fatSecretRequest({
        method: "foods.search",
        search_expression: query.trim(),
        max_results: "20",
        format: "json",
      });

      return jsonResponse(data);
    }

    if (action === "getFood") {
      if (!foodId) {
        return errorResponse("foodId is required", 400);
      }

      const data = await fatSecretRequest({
        method: "food.get.v4",
        food_id: String(foodId),
        format: "json",
      });

      return jsonResponse(data);
    }

    return errorResponse("Unknown action. Use search or getFood.", 400);
  } catch (error) {
    return errorResponse(
      error instanceof Error ? error.message : "Unexpected error",
      500,
    );
  }
});

async function getAccessToken(): Promise<string> {
  if (cachedToken && Date.now() < tokenExpiry) {
    return cachedToken;
  }

  const clientId = Deno.env.get("FATSECRET_CLIENT_ID");
  const clientSecret = Deno.env.get("FATSECRET_CLIENT_SECRET");

  if (!clientId || !clientSecret) {
    throw new Error("FATSECRET_CLIENT_ID and FATSECRET_CLIENT_SECRET not set");
  }

  const credentials = btoa(`${clientId}:${clientSecret}`);
  const response = await fetch("https://oauth.fatsecret.com/connect/token", {
    method: "POST",
    headers: {
      Authorization: `Basic ${credentials}`,
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body: "grant_type=client_credentials&scope=basic",
  });

  if (!response.ok) {
    const body = await response.text();
    throw new Error(`FatSecret auth failed (${response.status}): ${body}`);
  }

  const data = await response.json();
  cachedToken = data.access_token;
  const expiresIn = Number(data.expires_in ?? 86400);
  tokenExpiry = Date.now() + (expiresIn - 60) * 1000;

  if (!cachedToken) {
    throw new Error("FatSecret returned no access token");
  }

  return cachedToken;
}

async function fatSecretRequest(
  params: Record<string, string>,
): Promise<Record<string, unknown>> {
  const token = await getAccessToken();
  const body = new URLSearchParams(params).toString();

  const response = await fetch("https://platform.fatsecret.com/rest/server.api", {
    method: "POST",
    headers: {
      Authorization: `Bearer ${token}`,
      "Content-Type": "application/x-www-form-urlencoded",
    },
    body,
  });

  if (!response.ok) {
    const text = await response.text();
    throw new Error(`FatSecret API error (${response.status}): ${text}`);
  }

  const data = await response.json();
  if (data.error) {
    const message = data.error?.message ?? JSON.stringify(data.error);
    throw new Error(message);
  }

  return data;
}

function jsonResponse(payload: unknown): Response {
  return new Response(JSON.stringify(payload), {
    status: 200,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}

function errorResponse(message: string, status: number): Response {
  return new Response(JSON.stringify({ error: message }), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json" },
  });
}
