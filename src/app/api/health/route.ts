import { NextResponse } from "next/server";

export async function GET() {
  const hasUrl = Boolean(process.env.NEXT_PUBLIC_SUPABASE_URL);
  const hasAnonKey = Boolean(process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY);
  const hasServiceKey = Boolean(process.env.SUPABASE_SERVICE_ROLE_KEY);

  return NextResponse.json({
    app: "zaap-platform",
    status: "ok",
    env: {
      supabaseUrlConfigured: hasUrl,
      supabaseAnonKeyConfigured: hasAnonKey,
      supabaseServiceKeyConfigured: hasServiceKey,
    },
  });
}
