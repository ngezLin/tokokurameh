import * as THREE from "three";

// Cache created textures so we don't recreate them every frame
const textureCache = new Map();

function createOffscreenCanvas(width, height) {
  const canvas = document.createElement("canvas");
  canvas.width = width;
  canvas.height = height;
  return canvas;
}

// 1. Cement Sack Texture (Semen Gresik)
export function getCementSackTexture() {
  if (textureCache.has("cement_sack")) return textureCache.get("cement_sack");

  const canvas = createOffscreenCanvas(512, 512);
  const ctx = canvas.getContext("2d");

  // Kraft paper / woven sack background
  ctx.fillStyle = "#e5ded4";
  ctx.fillRect(0, 0, 512, 512);

  // Subtle paper grain
  ctx.fillStyle = "#d8cfc2";
  for (let i = 0; i < 400; i++) {
    ctx.fillRect(Math.random() * 512, Math.random() * 512, 2, 4);
  }

  // Red top and bottom header bands
  ctx.fillStyle = "#dc2626";
  ctx.fillRect(0, 20, 512, 70);
  ctx.fillRect(0, 420, 512, 70);

  // White header text
  ctx.fillStyle = "#ffffff";
  ctx.font = "bold 34px sans-serif";
  ctx.textAlign = "center";
  ctx.fillText("SEMEN GRESIK", 256, 68);

  // Center emblem
  ctx.beginPath();
  ctx.arc(256, 230, 80, 0, Math.PI * 2);
  ctx.fillStyle = "#dc2626";
  ctx.fill();
  ctx.lineWidth = 6;
  ctx.strokeStyle = "#ffffff";
  ctx.stroke();

  // Emblem inner text
  ctx.fillStyle = "#ffffff";
  ctx.font = "bold 26px sans-serif";
  ctx.fillText("PORTLAND", 256, 225);
  ctx.font = "bold 38px sans-serif";
  ctx.fillText("40 KG", 256, 265);

  // Bottom info text
  ctx.fillStyle = "#1e293b";
  ctx.font = "bold 20px sans-serif";
  ctx.fillText("KUAT • KOKOH • TERPERCAYA", 256, 360);
  ctx.font = "16px sans-serif";
  ctx.fillText("SNI 2049:2015  |  PRODUK RESMI", 256, 388);

  // Bottom red band text
  ctx.fillStyle = "#ffffff";
  ctx.font = "bold 24px sans-serif";
  ctx.fillText("KLAMPIS DEPO SURABAYA", 256, 465);

  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  textureCache.set("cement_sack", texture);
  return texture;
}

// 2. Mortar Bag Texture (MU-380)
export function getMortarTexture() {
  if (textureCache.has("mortar_sack")) return textureCache.get("mortar_sack");

  const canvas = createOffscreenCanvas(512, 512);
  const ctx = canvas.getContext("2d");

  ctx.fillStyle = "#f1f5f9";
  ctx.fillRect(0, 0, 512, 512);

  // Blue diagonal/horizontal brand band
  ctx.fillStyle = "#1d4ed8";
  ctx.fillRect(0, 40, 512, 100);

  ctx.fillStyle = "#ffffff";
  ctx.font = "900 48px sans-serif";
  ctx.textAlign = "center";
  ctx.fillText("MU - 380", 256, 108);

  // Yellow accent strip
  ctx.fillStyle = "#facc15";
  ctx.fillRect(0, 140, 512, 20);

  // Description
  ctx.fillStyle = "#0f172a";
  ctx.font = "bold 28px sans-serif";
  ctx.fillText("PEREKAT BATA RINGAN", 256, 240);

  ctx.fillStyle = "#3b82f6";
  ctx.font = "bold 22px sans-serif";
  ctx.fillText("THIN BED MORTAR • 40 KG", 256, 280);

  // Blue bottom
  ctx.fillStyle = "#1d4ed8";
  ctx.fillRect(0, 420, 512, 70);
  ctx.fillStyle = "#ffffff";
  ctx.font = "bold 24px sans-serif";
  ctx.fillText("KLAMPIS DEPO READY", 256, 465);

  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  textureCache.set("mortar_sack", texture);
  return texture;
}

// 3. Paint Can Label (Dulux / Nippon)
export function getPaintCanTexture(brandName = "DULUX CATYLAC", colorHex = "#f59e0b") {
  const key = `paint_${brandName}`;
  if (textureCache.has(key)) return textureCache.get(key);

  const canvas = createOffscreenCanvas(512, 256);
  const ctx = canvas.getContext("2d");

  // Base background
  ctx.fillStyle = "#ffffff";
  ctx.fillRect(0, 0, 512, 256);

  // Colored banner
  ctx.fillStyle = colorHex;
  ctx.fillRect(0, 20, 512, 80);

  // Brand Name
  ctx.fillStyle = "#ffffff";
  ctx.font = "bold 34px sans-serif";
  ctx.textAlign = "center";
  ctx.fillText(brandName, 256, 75);

  // Interior detail
  ctx.fillStyle = "#1e293b";
  ctx.font = "bold 22px sans-serif";
  ctx.fillText("CAT TEMBOK BERKUALITAS", 256, 145);

  ctx.fillStyle = "#64748b";
  ctx.font = "18px sans-serif";
  ctx.fillText("Warna Cerah Tahan Lama • 25 KG", 256, 180);

  // Bottom stripe
  ctx.fillStyle = colorHex;
  ctx.fillRect(0, 220, 512, 20);

  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  textureCache.set(key, texture);
  return texture;
}

// 4. Main Store Signboard Billboard
export function getMainStoreSignTexture() {
  if (textureCache.has("store_sign")) return textureCache.get("store_sign");

  const canvas = createOffscreenCanvas(1024, 256);
  const ctx = canvas.getContext("2d");

  // Red backdrop with gradient
  const grad = ctx.createLinearGradient(0, 0, 1024, 0);
  grad.addColorStop(0, "#b91c1c");
  grad.addColorStop(0.5, "#dc2626");
  grad.addColorStop(1, "#b91c1c");
  ctx.fillStyle = grad;
  ctx.fillRect(0, 0, 1024, 256);

  // Border gold
  ctx.lineWidth = 12;
  ctx.strokeStyle = "#facc15";
  ctx.strokeRect(10, 10, 1004, 236);

  // Main title
  ctx.fillStyle = "#ffffff";
  ctx.font = "900 64px sans-serif";
  ctx.textAlign = "center";
  ctx.shadowColor = "rgba(0,0,0,0.6)";
  ctx.shadowBlur = 10;
  ctx.fillText("KLAMPIS DEPO", 512, 95);

  // Subtitle
  ctx.fillStyle = "#fef08a";
  ctx.font = "bold 32px sans-serif";
  ctx.shadowBlur = 4;
  ctx.fillText("PUSAT BAHAN BANGUNAN & MATERIAL SURABAYA", 512, 150);

  // Badge pill
  ctx.shadowBlur = 0;
  ctx.fillStyle = "#ffffff";
  ctx.font = "bold 20px sans-serif";
  ctx.fillText("📞 0851-0054-9376  •  HARGA JUJUR  •  SIAP KIRIM LANGSUNG", 512, 205);

  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  textureCache.set("store_sign", texture);
  return texture;
}

// 5. Zone Aisle Hanging Signs
export function getZoneSignTexture(zoneTitle, subTitle, bgColor = "#1e293b", textColor = "#facc15") {
  const key = `zone_${zoneTitle}`;
  if (textureCache.has(key)) return textureCache.get(key);

  const canvas = createOffscreenCanvas(512, 160);
  const ctx = canvas.getContext("2d");

  ctx.fillStyle = bgColor;
  ctx.fillRect(0, 0, 512, 160);

  ctx.lineWidth = 6;
  ctx.strokeStyle = textColor;
  ctx.strokeRect(6, 6, 500, 148);

  ctx.fillStyle = textColor;
  ctx.font = "bold 32px sans-serif";
  ctx.textAlign = "center";
  ctx.fillText(zoneTitle, 256, 65);

  ctx.fillStyle = "#ffffff";
  ctx.font = "20px sans-serif";
  ctx.fillText(subTitle, 256, 115);

  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  textureCache.set(key, texture);
  return texture;
}

// 6. Delivery Truck Door Logo
export function getTruckDoorTexture() {
  if (textureCache.has("truck_door")) return textureCache.get("truck_door");

  const canvas = createOffscreenCanvas(256, 256);
  const ctx = canvas.getContext("2d");

  ctx.fillStyle = "#ffffff";
  ctx.fillRect(0, 0, 256, 256);

  ctx.fillStyle = "#dc2626";
  ctx.fillRect(10, 10, 236, 236);

  ctx.fillStyle = "#ffffff";
  ctx.font = "900 26px sans-serif";
  ctx.textAlign = "center";
  ctx.fillText("KLAMPIS", 128, 80);
  ctx.fillText("DEPO", 128, 115);

  ctx.fillStyle = "#facc15";
  ctx.font = "bold 15px sans-serif";
  ctx.fillText("DELIVERY SERVICE", 128, 155);

  ctx.fillStyle = "#ffffff";
  ctx.font = "bold 14px sans-serif";
  ctx.fillText("0851-0054-9376", 128, 195);

  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  textureCache.set("truck_door", texture);
  return texture;
}

// 7. Ground Concrete Floor Texture with Grid
export function getWarehouseFloorTexture() {
  if (textureCache.has("floor_concrete")) return textureCache.get("floor_concrete");

  const canvas = createOffscreenCanvas(512, 512);
  const ctx = canvas.getContext("2d");

  // Light polished industrial concrete
  ctx.fillStyle = "#e2e8f0";
  ctx.fillRect(0, 0, 512, 512);

  // Subtle mottled texture
  ctx.fillStyle = "#cbd5e1";
  for (let i = 0; i < 600; i++) {
    ctx.fillRect(Math.random() * 512, Math.random() * 512, 3, 3);
  }

  // Expansion joint grid lines
  ctx.strokeStyle = "#94a3b8";
  ctx.lineWidth = 3;
  ctx.strokeRect(0, 0, 512, 512);
  ctx.strokeRect(0, 0, 256, 256);
  ctx.strokeRect(256, 0, 256, 256);
  ctx.strokeRect(0, 256, 256, 256);
  ctx.strokeRect(256, 256, 256, 256);

  const texture = new THREE.CanvasTexture(canvas);
  texture.wrapS = THREE.RepeatWrapping;
  texture.wrapT = THREE.RepeatWrapping;
  texture.repeat.set(8, 8);
  texture.colorSpace = THREE.SRGBColorSpace;
  textureCache.set("floor_concrete", texture);
  return texture;
}

// 8. Cashier Screen Texture
export function getCashierScreenTexture() {
  if (textureCache.has("pos_screen")) return textureCache.get("pos_screen");

  const canvas = createOffscreenCanvas(256, 160);
  const ctx = canvas.getContext("2d");

  ctx.fillStyle = "#0f172a";
  ctx.fillRect(0, 0, 256, 160);

  ctx.fillStyle = "#22c55e";
  ctx.font = "bold 16px monospace";
  ctx.fillText("KLAMPIS DEPO POS", 15, 25);

  ctx.fillStyle = "#e2e8f0";
  ctx.font = "12px monospace";
  ctx.fillText("ITEM: SEMEN GRESIK 40KG", 15, 55);
  ctx.fillText("QTY : 15 SAK", 15, 75);
  ctx.fillText("HARGA: Rp 58.000", 15, 95);

  ctx.fillStyle = "#facc15";
  ctx.font = "bold 15px monospace";
  ctx.fillText("TOTAL: Rp 870.000", 15, 130);

  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  textureCache.set("pos_screen", texture);
  return texture;
}
