/** @type {import('next').NextConfig} */
const nextConfig = {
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
