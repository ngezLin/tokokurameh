export const businessStructuredData = {
  "@context": "https://schema.org",
  "@type": "HardwareStore",
  "@id": "https://klampisdepo.com/#store",
  name: "UD. Klampis Depo - Toko Bahan Bangunan Surabaya",
  alternateName: [
    "Klampis Depo",
    "Toko Bangunan Klampis Depo",
    "Tokoku Rameh Klampis",
  ],
  description:
    "Toko bahan bangunan terlengkap dan terpercaya di Sukolilo Surabaya. Menyediakan semen, pasir, besi beton, cat tembok, dan pipa PVC dengan armada pengiriman cepat.",
  image: "https://klampisdepo.com/logo512.png",
  url: "https://klampisdepo.com",
  telephone: "+6285100549376",
  priceRange: "$$",
  currenciesAccepted: "IDR",
  paymentAccepted: "Cash, QRIS, Bank Transfer",
  address: {
    "@type": "PostalAddress",
    streetAddress: "Jl. Klampis Harapan No. G-168, Klampis Ngasem",
    addressLocality: "Sukolilo, Surabaya",
    postalCode: "60117",
    addressRegion: "Jawa Timur",
    addressCountry: "ID",
  },
  geo: {
    "@type": "GeoCoordinates",
    latitude: -7.2952918,
    longitude: 112.7793589,
  },
  hasMap: "https://maps.google.com/?cid=11563968270146053083",
  areaServed: [
    { "@type": "City", name: "Surabaya" },
    { "@type": "AdministrativeArea", name: "Sukolilo" },
    { "@type": "AdministrativeArea", name: "Klampis Ngasem" },
    { "@type": "AdministrativeArea", name: "Mulyorejo" },
    { "@type": "AdministrativeArea", name: "Rungkut" },
    { "@type": "AdministrativeArea", name: "Gubeng" },
    { "@type": "AdministrativeArea", name: "Tenggilis Mejoyo" },
  ],
  openingHoursSpecification: {
    "@type": "OpeningHoursSpecification",
    dayOfWeek: [
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
      "Sunday",
    ],
    opens: "08:00",
    closes: "17:00",
  },
  hasOfferCatalog: {
    "@type": "OfferCatalog",
    name: "Katalog Material Bahan Bangunan",
    itemListElement: [
      {
        "@type": "Offer",
        itemOffered: {
          "@type": "Product",
          name: "Semen Gresik 40kg & Semen Mortar",
        },
      },
      {
        "@type": "Offer",
        itemOffered: {
          "@type": "Product",
          name: "Pasir Cor Lumajang & Pasir Pasang",
        },
      },
      {
        "@type": "Offer",
        itemOffered: {
          "@type": "Product",
          name: "Besi Beton Polos & Ulir SNI",
        },
      },
      {
        "@type": "Offer",
        itemOffered: {
          "@type": "Product",
          name: "Cat Tembok Dulux, Nippon Paint & Avian",
        },
      },
      {
        "@type": "Offer",
        itemOffered: {
          "@type": "Product",
          name: "Bata Ringan Hebel & Bata Merah",
        },
      },
      {
        "@type": "Offer",
        itemOffered: {
          "@type": "Product",
          name: "Pipa PVC Rucika & Kran Sanitari",
        },
      },
    ],
  },
  sameAs: [
    "https://www.instagram.com/depoklampis/",
    "https://www.tokopedia.com/klampisdepo",
  ],
};

export const faqStructuredData = {
  "@context": "https://schema.org",
  "@type": "FAQPage",
  mainEntity: [
    {
      "@type": "Question",
      name: "Di mana lokasi toko bangunan Klampis Depo di Surabaya?",
      acceptedAnswer: {
        "@type": "Answer",
        text: "UD. Klampis Depo berlokasi di Jl. Klampis Harapan No. G-168, Klampis Ngasem, Sukolilo, Surabaya (Dekat Bundaran MERR Sukolilo). Buka setiap hari dari jam 08:00 - 17:00.",
      },
    },
    {
      "@type": "Question",
      name: "Apakah bisa kirim bahan bangunan di hari yang sama ke lokasi proyek?",
      acceptedAnswer: {
        "@type": "Answer",
        text: "Bisa! Kami memiliki armada pickup sendiri yang siap kirim semen, pasir, bata, besi beton, dan cat langsung ke lokasi proyek Anda di hari yang sama untuk seluruh wilayah Surabaya.",
      },
    },
    {
      "@type": "Question",
      name: "Apakah bisa bayar di tempat (COD) atau QRIS saat barang sampai?",
      acceptedAnswer: {
        "@type": "Answer",
        text: "Bisa. Anda dapat membayar melalui Transfer Bank, QRIS, atau Tunai (Cash on Delivery) saat armada kami tiba di lokasi Anda.",
      },
    },
  ],
};
