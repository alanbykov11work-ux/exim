/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  env: {
    // метка сборки: статика кэшируется браузером и сбрасывается только при новом деплое
    NEXT_PUBLIC_BUILD_TS: String(Date.now()),
  },
  async headers() {
    return [
      {
        source: "/:path*",
        headers: [
          // запрет встраивания сайта в чужие iframe (кликджекинг)
          { key: "X-Frame-Options", value: "DENY" },
          // CSP: только свой origin, Supabase и тайлы карты; inline нужен для SPA (onclick) и стилей Next
          { key: "Content-Security-Policy", value: "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob: https://*.basemaps.cartocdn.com https://nfqdbuzelohxjetdeuxn.supabase.co; font-src 'self' data:; connect-src 'self' https://nfqdbuzelohxjetdeuxn.supabase.co wss://nfqdbuzelohxjetdeuxn.supabase.co; frame-ancestors 'none'; object-src 'none'; base-uri 'self'; form-action 'self'" },
          // статика не должна отдаваться любым сайтам
          { key: "Access-Control-Allow-Origin", value: "https://exim-super-app.vercel.app" },
          { key: "X-Content-Type-Options", value: "nosniff" },
          { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
          {
            key: "Permissions-Policy",
            value: "camera=(), microphone=(), geolocation=(), payment=()",
          },
          {
            key: "Strict-Transport-Security",
            value: "max-age=63072000; includeSubDomains",
          },
        ],
      },
    ];
  },
};

export default nextConfig;
