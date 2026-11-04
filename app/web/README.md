# Tokoku Rameh Web

Next.js App Router frontend for UD. Klampis Depo. The public storefront and existing staff workflows use the same backend API and role permissions as before.

## Run locally

Requirements: Node.js 20.9 or newer.

```powershell
npm ci
npm run dev
```

Open [http://localhost:3000](http://localhost:3000). Set `NEXT_PUBLIC_API_URL` in `.env.local` when the API is not available at `https://api.klampisdepo.com`. To use the local Docker Compose API proxy, set it to `/api`.

## Build

```powershell
npm run build
```

Next.js exports the static site to `out/`. Docker and Capacitor use this directory. The existing API is consumed from the browser, so authentication tokens remain in local storage and are attached to API requests by the shared Axios client.

## Routes

- Public storefront: `/`
- Sign-in and access denied: `/login`, `/unauthorized`
- Staff screens: `/dashboard`, `/items`, `/logs`, `/history`
- Owner screen: `/subscription`
- Legacy redirects: `/audit`, `/cash-sessions`, `/po-bills`, `/attendance`
