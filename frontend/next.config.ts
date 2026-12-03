import type { NextConfig } from "next";
import path from "path";

const nextConfig: NextConfig = {
  /* config options here */
  output: "standalone",
  reactCompiler: true,
  outputFileTracingRoot: path.join(__dirname, ".."),
  // Ảnh CMS (/media/*) nằm trong MinIO. Có Caddy (prod) thì Caddy chuyển trước; không có Caddy
  // (pnpm dev, docker compose không overlay prod) thì Next chuyển hộ. MEDIA_ORIGIN đọc lúc build.
  async rewrites() {
    const origin = process.env.MEDIA_ORIGIN || "http://localhost:9000";
    return [{ source: "/media/:path*", destination: `${origin}/media/:path*` }];
  },
  // Keep the dashboard out of search results without naming it in robots.txt.
  async headers() {
    return [
      {
        source: "/dashboard/:path*",
        headers: [{ key: "X-Robots-Tag", value: "noindex, nofollow" }],
      },
    ];
  },
};

export default nextConfig;
