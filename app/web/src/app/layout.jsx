import Providers from "../components/Providers";
import { businessStructuredData, faqStructuredData } from "./structured-data";
import "./globals.css";

export const metadata = {
  metadataBase: new URL("https://klampisdepo.com"),
  title: {
    default:
      "Toko Bangunan Surabaya Terlengkap - UD. Klampis Depo | Kirim Hari Sama",
    template: "%s | UD. Klampis Depo",
  },
  description:
    "Toko bahan bangunan murah di Sukolilo Surabaya. Sedia Semen Gresik, pasir cor, besi beton, cat tembok, pipa PVC & hebel. Siap kirim hari ini ke lokasi proyek. Hubungi WA 0851-0054-9376.",
  keywords: [
    "toko bangunan surabaya",
    "toko bangunan sukolilo",
    "toko bangunan terdekat surabaya",
    "semen gresik surabaya",
    "harga pasir cor surabaya",
    "besi beton surabaya",
    "cat tembok surabaya",
    "pipa pvc surabaya",
    "klampis depo",
  ],
  alternates: {
    canonical: "/",
  },
  robots: {
    index: true,
    follow: true,
    googleBot: {
      index: true,
      follow: true,
      "max-image-preview": "large",
      "max-snippet": -1,
      "max-video-preview": -1,
    },
  },
  openGraph: {
    locale: "id_ID",
    type: "website",
    url: "/",
    siteName: "UD. Klampis Depo Surabaya",
    title:
      "Toko Bangunan Surabaya Terlengkap - UD. Klampis Depo | Kirim Hari Sama",
    description:
      "Toko bahan bangunan murah di Sukolilo Surabaya. Sedia Semen Gresik, pasir cor, besi beton, cat tembok, dan pipa PVC. Kirim cepat langsung ke lokasi proyek.",
    images: [
      {
        url: "/logo512.png",
        width: 512,
        height: 512,
      },
    ],
  },
  twitter: {
    card: "summary",
    title: "UD. Klampis Depo - Toko Bahan Bangunan Surabaya",
    description:
      "Katalog bahan bangunan lengkap di Sukolilo Surabaya: Semen, Pasir, Besi, Cat, dan Pipa. Pengiriman cepat hari yang sama.",
    images: ["/logo512.png"],
  },
  icons: {
    icon: "/favicon.ico",
  },
  manifest: "/manifest.json",
};

export default function RootLayout({ children }) {
  return (
    <html lang="id">
      <head>
        <link rel="preconnect" href="https://fonts.googleapis.com" />
        <link
          rel="preconnect"
          href="https://fonts.gstatic.com"
          crossOrigin="anonymous"
        />
        <link
          href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap"
          rel="stylesheet"
        />
      </head>
      <body>
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{
            __html: JSON.stringify(businessStructuredData).replace(
              /</g,
              "\\u003c",
            ),
          }}
        />
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{
            __html: JSON.stringify(faqStructuredData).replace(/</g, "\\u003c"),
          }}
        />
        <Providers>{children}</Providers>
      </body>
    </html>
  );
}
