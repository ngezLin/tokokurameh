# TokokuRameh POS Web

Next.js App Router staff point-of-sale frontend for UD. Klampis Depo. The public customer landing page is maintained separately in [ngezLin/klampisdepo](https://github.com/ngezLin/klampisdepo).

## Run locally

Requirements: Node.js 20.9 or newer.

```powershell
npm ci
npm run dev
```

Open [http://localhost:3000](http://localhost:3000), which redirects staff to the sign-in screen. Set `NEXT_PUBLIC_API_URL` in `.env.local` when the API is not available at `https://api.klampisdepo.com`.

## Build

```powershell
npm run build
```

Vercel uses the standard Next.js build output. The existing Docker/Nginx deployment continues to generate a static export in `out/`. The API is consumed from the browser, with authentication tokens stored in local storage and attached to API requests by the shared Axios client.

For Vercel, set the Root Directory to `app/web`, keep the Next.js framework preset, and leave Output Directory at its default. Do not override it to `out`.

## Routes

- Root: redirects to `/login`
- Sign-in and access denied: `/login`, `/unauthorized`
- Staff screens: `/dashboard`, `/items`, `/logs`, `/history`
- Owner screen: `/subscription`
- Legacy redirects: `/audit`, `/cash-sessions`, `/po-bills`, `/attendance`
