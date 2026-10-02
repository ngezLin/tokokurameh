// Klampis Depo Building Material Catalog & 3D Store Data

export const STORE_ZONES = {
  OVERVIEW: {
    id: "overview",
    name: "Tampak Toko (Semua)",
    cameraPos: [18, 16, 20],
    target: [0, 1.5, 0],
  },
  SEMEN: {
    id: "semen",
    name: "Zona Semen & Mortar",
    cameraPos: [-6, 6, 8],
    target: [-5, 1.5, 2],
  },
  CAT: {
    id: "cat",
    name: "Zona Cat & Finishing",
    cameraPos: [6, 6, 8],
    target: [5, 1.8, 2],
  },
  BESI: {
    id: "besi",
    name: "Zona Besi Beton & Baja",
    cameraPos: [-8, 6, -3],
    target: [-6, 1.5, -4],
  },
  BATA: {
    id: "bata",
    name: "Zona Bata & Pasir",
    cameraPos: [7, 6, -3],
    target: [5.5, 1.2, -4],
  },
  KASIR: {
    id: "kasir",
    name: "Meja Kasir & POS",
    cameraPos: [2, 4, 8],
    target: [0, 1.2, 5],
  },
  TRUK: {
    id: "truk",
    name: "Truk Pengiriman Depo",
    cameraPos: [-12, 6, 10],
    target: [-10, 1.5, 6],
  },
};

export const BUILDING_MATERIALS = [
  {
    id: "semen-gresik",
    name: "Semen Gresik 40 kg",
    brand: "Semen Indonesia",
    category: "Semen & Mortar",
    price: 58000,
    unit: "sak",
    zone: "semen",
    stock: 250,
    badge: "Terlaris",
    description: "Semen Portland tipe I berkualitas tinggi dengan formula kuat tekan awal dan akhir tinggi. Sangat cocok untuk pondasi, plesteran, acian, dan cor beton rumah.",
    specs: ["Berat: 40 kg", "Standar SNI 2049:2015", "Warna abu-abu homogen", "Cepat kering & padat"],
    colorHex: "#dc2626",
    pos3D: [-5, 1.2, 2],
  },
  {
    id: "mortar-mu380",
    name: "Mortar Utama MU-380 (Thin Bed)",
    brand: "Mortar Utama",
    category: "Semen & Mortar",
    price: 95000,
    unit: "sak",
    zone: "semen",
    stock: 85,
    badge: "Kualitas Premium",
    description: "Semen instan khusus perekat bata ringan (Hebel). Daya rekat ekstra kuat dengan ketebalan aplikasi tipis 3 mm, hemat pemakaian dan cepat kering.",
    specs: ["Kemasan: 40 kg", "Daya sebar: ± 10 m² / sak", "Ketebalan: 3 mm", "Standar internasional"],
    colorHex: "#2563eb",
    pos3D: [-5, 1.2, 4],
  },
  {
    id: "cat-dulux",
    name: "Dulux Catylac Interior Putih 25kg",
    brand: "Dulux",
    category: "Cat Tembok",
    price: 465000,
    unit: "pail",
    zone: "cat",
    stock: 40,
    badge: "Pilihan Tukang",
    description: "Cat tembok interior dengan teknologi Chroma Brite menghadirkan warna putih cemerlang yang bersih dan tahan lama. Tidak berbau menyengat dan bebas timbal.",
    specs: ["Isi: 25 kg (Pail)", "Daya sebar: 8-10 m²/kg", "Warna: Brilliant White", "Low VOC & Ramah Lingkungan"],
    colorHex: "#f8fafc",
    pos3D: [5.2, 1.8, 1.8],
  },
  {
    id: "cat-nodrop",
    name: "No Drop Waterproofing 4kg",
    brand: "Avian Brands",
    category: "Pelapis Anti Bocor",
    price: 195000,
    unit: "galon",
    zone: "cat",
    stock: 65,
    badge: "Anti Bocor",
    description: "Cat pelapis anti bocor nomor satu di Indonesia. Memiliki sifat elastis, kedap air, tahan cuaca panas dan hujan, sangat cocok untuk wuwungan atap dan dinding samping.",
    specs: ["Ukuran: 4 kg", "Elastisitas hingga 500%", "Tahan panas & hujan tropis", "Warna Abu-Abu / Putih"],
    colorHex: "#0284c7",
    pos3D: [5.2, 2.8, 2.2],
  },
  {
    id: "besi-10",
    name: "Besi Beton 10mm Ulir SNI (12m)",
    brand: "Krakatau Steel / Master Steel",
    category: "Besi & Baja",
    price: 72000,
    unit: "batang",
    zone: "besi",
    stock: 450,
    badge: "SNI Resmi",
    description: "Besi beton tulangan ulir (deformed bar) bersertifikat SNI resmi dengan toleransi ketat. Menjamin kekuatan struktur kolom, balok, dan sloof tahan gempa.",
    specs: ["Diameter: 10 mm", "Panjang: 12 meter", "Profil: Ulir (Deformed)", "Kekuatan tarik tinggi TS420B"],
    colorHex: "#475569",
    pos3D: [-6, 1.5, -4],
  },
  {
    id: "spandek-roof",
    name: "Atap Spandek Galvalum 0.3mm",
    brand: "Kencana / Bluescope",
    category: "Atap & Baja Ringan",
    price: 55000,
    unit: "meter",
    zone: "besi",
    stock: 160,
    badge: "Tahan Karat",
    description: "Atap gelombang spandek berbahan baja lapis seng dan aluminium (Zincalume/Galvalum). Ringan, tidak mudah pecah, dan tahan karat hingga belasan tahun.",
    specs: ["Tebal: 0.30 mm", "Lebar efektif: 1 meter", "Panjang custom: 3m / 4m / 6m", "Anti rayap & anti jamur"],
    colorHex: "#94a3b8",
    pos3D: [-6, 1.5, -2],
  },
  {
    id: "bata-merah",
    name: "Bata Merah Press Bakar Jumbo",
    brand: "Lokal Mojokerto / Krian",
    category: "Bata & Batako",
    price: 850,
    unit: "pcs",
    zone: "bata",
    stock: 6000,
    badge: "Paling Kokoh",
    description: "Bata merah pres padat pembakaran matang kayu bakar. Ukuran presisi, tidak mudah pecah saat diangkut, dan membuat dinding rumah lebih sejuk dan kedap.",
    specs: ["Ukuran: 20 x 10 x 5 cm", "Material: Tanah liat pilihan", "Kepadatan tinggi", "Pembakaran sempurna merah cerah"],
    colorHex: "#b91c1c",
    pos3D: [5.5, 0.9, -4.5],
  },
  {
    id: "bata-hebel",
    name: "Bata Ringan Hebel AAC 10 cm",
    brand: "Citicon / Grand Elephant",
    category: "Bata & Batako",
    price: 10500,
    unit: "pcs",
    zone: "bata",
    stock: 1400,
    badge: "Cepat Pasang",
    description: "Bata ringan Autoclaved Aerated Concrete (AAC) kualitas Grade A. Sudut siku presisi, bobot ringan mempercepat proyek dan meringankan beban pondasi gedung.",
    specs: ["Ukuran: 60 x 20 x 10 cm", "Isi per kubik: 83 pcs", "Daya serap panas sangat rendah", "Tahan api hingga 4 jam"],
    colorHex: "#e2e8f0",
    pos3D: [5.5, 1.1, -2.5],
  },
  {
    id: "pasir-lumajang",
    name: "Pasir Hitam Lumajang (1 Pick-up)",
    brand: "Erupsi Gunung Semeru",
    category: "Pasir & Agregat",
    price: 850000,
    unit: "rit",
    zone: "bata",
    stock: 18,
    badge: "Kualitas Super",
    description: "Pasir vulkanik Lumajang asli dengan butiran kasar tajam berkadar lumpur sangat rendah (< 1%). Pasir terbaik untuk cor beton mutu tinggi K-250 ke atas.",
    specs: ["Volume: ± 1.5 m³ (1 Bak Mobil Pick-up)", "Bebas sampah & minim lumpur", "Warna hitam keabuan khas vulkanik", "Langsung siap campur semen"],
    colorHex: "#1e293b",
    pos3D: [7.5, 0.7, -4.2],
  },
];

// WhatsApp Checkout message generator
export function createWhatsAppOrderLink(items, customerName = "") {
  const phone = "6285100549376"; // Klampis Depo official WhatsApp
  let text = `*HALO KLAMPIS DEPO, SAYA MAU PESAN MATERIAL BANGUNAN*\n`;
  if (customerName) {
    text += `Nama Pembeli: ${customerName}\n`;
  }
  text += `Tanggal: ${new Date().toLocaleDateString("id-ID", {
    weekday: "long",
    year: "numeric",
    month: "long",
    day: "numeric",
  })}\n\n`;
  text += `*DAFTAR PESANAN MATERIAL (DARI TOKO 3D):*\n`;

  let grandTotal = 0;
  items.forEach((item, idx) => {
    const subtotal = (item.price || 0) * (item.qty || 1);
    grandTotal += subtotal;
    text += `${idx + 1}. *${item.name}*\n   Jumlah: ${item.qty} ${item.unit} x Rp ${(item.price || 0).toLocaleString("id-ID")} = Rp ${subtotal.toLocaleString("id-ID")}\n`;
  });

  text += `\n*TOTAL PERKIRAAN: Rp ${grandTotal.toLocaleString("id-ID")}*\n\n`;
  text += `Mohon info ketersediaan stok & ongkos kirim ke alamat saya.\nTerima kasih Klampis Depo!`;

  return `https://wa.me/${phone}?text=${encodeURIComponent(text)}`;
}

// Single item direct order link
export function createSingleItemOrderLink(item, qty = 1) {
  const phone = "6285100549376";
  const subtotal = item.price * qty;
  const text = `*PESANAN MATERIAL KLAMPIS DEPO (TOKO 3D)*\n\nHalo Klampis Depo, saya tertarik membeli:\n*${item.name}*\nJumlah: ${qty} ${item.unit}\nTotal: Rp ${subtotal.toLocaleString("id-ID")}\n\nMohon info kesiapan stok dan jadwal pengiriman ke lokasi saya. Terima kasih!`;
  return `https://wa.me/${phone}?text=${encodeURIComponent(text)}`;
}
