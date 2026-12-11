# Web POS

The Next.js web POS source and local development instructions are in [`app/web/README.md`](../../app/web/README.md).

For Vercel, set the project root directory to `app/web` and use the default Next.js output directory. The web Dockerfile builds a static export and serves it with Nginx; set `NEXT_PUBLIC_API_URL` at build time when the API is not served through the same origin.
