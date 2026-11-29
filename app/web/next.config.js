/** @type {import('next').NextConfig} */
const nextConfig = {
  ...(process.env.VERCEL === "1" ? {} : { output: "export" }),
  trailingSlash: true,
  agentRules: false,
  turbopack: {
    root: __dirname,
  },
  images: {
    unoptimized: true,
  },
};

module.exports = nextConfig;
