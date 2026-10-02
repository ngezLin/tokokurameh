import React, { useEffect, useRef, useState, useCallback } from "react";
import * as THREE from "three";
import { OrbitControls } from "three/examples/jsm/controls/OrbitControls.js";
import { soundFX } from "./audioEffects";
import { Bell, RotateCcw, Volume2, VolumeX, Sparkles } from "lucide-react";

/**
 * Creates a canvas texture simulating Tokoku Rameh POS screen
 */
function createPosScreenTexture() {
  const canvas = document.createElement("canvas");
  canvas.width = 256;
  canvas.height = 192;
  const ctx = canvas.getContext("2d");

  // Background
  ctx.fillStyle = "#0f172a";
  ctx.fillRect(0, 0, 256, 192);

  // Top header bar
  ctx.fillStyle = "#dc2626";
  ctx.fillRect(0, 0, 256, 32);
  ctx.fillStyle = "#ffffff";
  ctx.font = "bold 13px sans-serif";
  ctx.fillText("TOKOKU RAMEH POS", 12, 21);

  // Order items list
  ctx.fillStyle = "#94a3b8";
  ctx.font = "11px sans-serif";
  ctx.fillText("1x Semen Gresik 40kg", 14, 56);
  ctx.fillStyle = "#38bdf8";
  ctx.fillText("Rp 55.000", 185, 56);

  ctx.fillStyle = "#94a3b8";
  ctx.fillText("1x Cat Dulux Catylac 5kg", 14, 76);
  ctx.fillStyle = "#38bdf8";
  ctx.fillText("Rp 70.000", 185, 76);

  ctx.strokeStyle = "#334155";
  ctx.lineWidth = 1;
  ctx.beginPath();
  ctx.moveTo(14, 92);
  ctx.lineTo(242, 92);
  ctx.stroke();

  // Total
  ctx.fillStyle = "#ffffff";
  ctx.font = "bold 12px sans-serif";
  ctx.fillText("TOTAL", 14, 114);
  ctx.fillStyle = "#4ade80";
  ctx.font = "bold 14px sans-serif";
  ctx.fillText("Rp 125.000", 168, 114);

  // Green Pay button
  ctx.fillStyle = "#16a34a";
  ctx.beginPath();
  ctx.roundRect(14, 134, 228, 42, 6);
  ctx.fill();
  ctx.fillStyle = "#ffffff";
  ctx.font = "bold 14px sans-serif";
  ctx.textAlign = "center";
  ctx.fillText("BAYAR (QRIS / CASH)", 128, 160);

  const texture = new THREE.CanvasTexture(canvas);
  texture.anisotropy = 4;
  return texture;
}

/**
 * Creates QRIS standee texture
 */
function createQrisTexture() {
  const canvas = document.createElement("canvas");
  canvas.width = 128;
  canvas.height = 160;
  const ctx = canvas.getContext("2d");

  // Acrylic white background
  ctx.fillStyle = "#ffffff";
  ctx.fillRect(0, 0, 128, 160);

  // QRIS header
  ctx.fillStyle = "#dc2626";
  ctx.fillRect(0, 0, 128, 28);
  ctx.fillStyle = "#ffffff";
  ctx.font = "bold 13px sans-serif";
  ctx.textAlign = "center";
  ctx.fillText("QRIS", 64, 19);

  // Simulated QR Code
  ctx.fillStyle = "#000000";
  const size = 70;
  const startX = 29;
  const startY = 38;
  ctx.fillRect(startX, startY, size, size);

  ctx.fillStyle = "#ffffff";
  ctx.fillRect(startX + 6, startY + 6, size - 12, size - 12);

  // QR blocks
  ctx.fillStyle = "#000000";
  ctx.fillRect(startX + 10, startY + 10, 16, 16);
  ctx.fillRect(startX + 44, startY + 10, 16, 16);
  ctx.fillRect(startX + 10, startY + 44, 16, 16);
  ctx.fillRect(startX + 28, startY + 28, 14, 14);

  ctx.fillStyle = "#475569";
  ctx.font = "bold 9px sans-serif";
  ctx.fillText("KLAMPIS DEPO", 64, 128);
  ctx.fillStyle = "#16a34a";
  ctx.font = "8px sans-serif";
  ctx.fillText("NMID: ID1020038841", 64, 144);

  return new THREE.CanvasTexture(canvas);
}

/**
 * Creates Paint Can texture
 */
function createPaintCanTexture() {
  const canvas = document.createElement("canvas");
  canvas.width = 256;
  canvas.height = 256;
  const ctx = canvas.getContext("2d");

  ctx.fillStyle = "#1e3a8a";
  ctx.fillRect(0, 0, 256, 256);

  ctx.fillStyle = "#dc2626";
  ctx.fillRect(0, 0, 256, 40);

  ctx.fillStyle = "#ffffff";
  ctx.font = "bold 26px sans-serif";
  ctx.textAlign = "center";
  ctx.fillText("DULUX", 128, 90);

  ctx.fillStyle = "#38bdf8";
  ctx.font = "bold 16px sans-serif";
  ctx.fillText("CAT TEMBOK 5KG", 128, 120);

  ctx.fillStyle = "#facc15";
  ctx.font = "14px sans-serif";
  ctx.fillText("★ Interior Anti-Bocor ★", 128, 155);

  return new THREE.CanvasTexture(canvas);
}

export default function CashierMini3D({ className = "" }) {
  const mountRef = useRef(null);
  const controlsRef = useRef(null);
  const bellMeshRef = useRef(null);
  const cashierArmRef = useRef(null);
  const cashierHeadRef = useRef(null);
  const customerHeadRef = useRef(null);

  const [soundEnabled, setSoundEnabled] = useState(true);
  const [activeSpeechIndex, setActiveSpeechIndex] = useState(0);
  const [bellRings, setBellRings] = useState(0);
  const [showNotification, setShowNotification] = useState("");

  const speechDialogues = [
    { speaker: "Kasir", text: "Selamat siang Pak! Semen Gresik 1 sak & Cat Dulux ya?", isCashier: true },
    { speaker: "Pelanggan", text: "Iya Mbak, total belanjaannya berapa?", isCashier: false },
    { speaker: "Kasir", text: "Total Rp 125.000, bisa bayar pakai QRIS atau Tunai.", isCashier: true },
    { speaker: "Pelanggan", text: "Siap, saya scan QRIS di meja ya Mbak!", isCashier: false },
    { speaker: "Kasir", text: "Pembayaran terverifikasi! Nota otomatis tersimpan. Terima kasih!", isCashier: true },
  ];

  // Rotate dialogues every 4 seconds
  useEffect(() => {
    const timer = setInterval(() => {
      setActiveSpeechIndex((prev) => (prev + 1) % speechDialogues.length);
    }, 4500);
    return () => clearInterval(timer);
  }, [speechDialogues.length]);

  const ringBell = useCallback(() => {
    soundFX.playCashRegister();
    setBellRings((prev) => prev + 1);
    setShowNotification("Ting! Pesanan kasir diproses 🔔");
    setTimeout(() => setShowNotification(""), 2200);

    // Bounce bell in 3D
    if (bellMeshRef.current) {
      bellMeshRef.current.position.y = 1.04;
      setTimeout(() => {
        if (bellMeshRef.current) bellMeshRef.current.position.y = 1.01;
      }, 150);
    }

    // Cashier head nod
    if (cashierHeadRef.current) {
      cashierHeadRef.current.rotation.x = 0.2;
      setTimeout(() => {
        if (cashierHeadRef.current) cashierHeadRef.current.rotation.x = 0;
      }, 300);
    }
  }, []);

  const resetCamera = useCallback(() => {
    if (controlsRef.current) {
      controlsRef.current.reset();
      controlsRef.current.object.position.set(2.8, 2.2, 3.2);
      controlsRef.current.target.set(0, 0.95, 0);
      controlsRef.current.update();
    }
  }, []);

  const toggleSound = () => {
    const next = soundFX.toggle();
    setSoundEnabled(next);
  };

  useEffect(() => {
    const container = mountRef.current;
    if (!container) return;

    // 1. Scene & Setup
    const scene = new THREE.Scene();
    scene.background = new THREE.Color(0xf8fafc); // Clean Tailwind slate-50

    const width = container.clientWidth || 400;
    const height = container.clientHeight || 360;

    const camera = new THREE.PerspectiveCamera(40, width / height, 0.1, 50);
    camera.position.set(2.8, 2.2, 3.2);

    const renderer = new THREE.WebGLRenderer({
      antialias: true,
      alpha: true,
      powerPreference: "high-performance",
    });
    renderer.setSize(width, height);
    renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
    renderer.shadowMap.enabled = true;
    renderer.shadowMap.type = THREE.PCFSoftShadowMap;
    renderer.toneMapping = THREE.ACESFilmicToneMapping;
    renderer.toneMappingExposure = 1.15;

    container.innerHTML = "";
    container.appendChild(renderer.domElement);

    const controls = new OrbitControls(camera, renderer.domElement);
    controlsRef.current = controls;
    controls.enableDamping = true;
    controls.dampingFactor = 0.05;
    controls.minDistance = 2.2;
    controls.maxDistance = 5.5;
    controls.minPolarAngle = Math.PI / 4;
    controls.maxPolarAngle = Math.PI / 2.05;
    controls.target.set(0, 0.95, 0);
    controls.autoRotate = true;
    controls.autoRotateSpeed = 0.9;

    // Pause auto-rotation when user touches/drags
    controls.addEventListener("start", () => {
      controls.autoRotate = false;
    });

    // 2. Lighting
    const ambientLight = new THREE.AmbientLight(0xffffff, 0.85);
    scene.add(ambientLight);

    const mainLight = new THREE.DirectionalLight(0xfff5ea, 1.3);
    mainLight.position.set(4, 6, 4);
    mainLight.castShadow = true;
    mainLight.shadow.mapSize.width = 1024;
    mainLight.shadow.mapSize.height = 1024;
    mainLight.shadow.camera.near = 0.5;
    mainLight.shadow.camera.far = 15;
    const d = 2.5;
    mainLight.shadow.camera.left = -d;
    mainLight.shadow.camera.right = d;
    mainLight.shadow.camera.top = d;
    mainLight.shadow.camera.bottom = -d;
    mainLight.shadow.bias = -0.0005;
    scene.add(mainLight);

    const fillLight = new THREE.DirectionalLight(0x93c5fd, 0.45);
    fillLight.position.set(-4, 3, -3);
    scene.add(fillLight);

    // Warm spotlight directly focusing on the counter
    const counterSpot = new THREE.SpotLight(0xffedd5, 0.8, 8, Math.PI / 4, 0.3);
    counterSpot.position.set(0, 3.5, 0.2);
    counterSpot.target.position.set(0, 0.9, 0);
    scene.add(counterSpot);
    scene.add(counterSpot.target);

    // 3. Circular Studio Floor Pedestal
    const pedestalGeo = new THREE.CylinderGeometry(1.65, 1.7, 0.1, 48);
    const pedestalMat = new THREE.MeshStandardMaterial({
      color: 0xffffff,
      roughness: 0.3,
      metalness: 0.05,
    });
    const pedestal = new THREE.Mesh(pedestalGeo, pedestalMat);
    pedestal.position.y = -0.05;
    pedestal.receiveShadow = true;
    scene.add(pedestal);

    // Pedestal rim ring (Tokoku Rameh subtle red accent)
    const rimGeo = new THREE.TorusGeometry(1.68, 0.015, 16, 64);
    const rimMat = new THREE.MeshStandardMaterial({ color: 0xdc2626, roughness: 0.4 });
    const rim = new THREE.Mesh(rimGeo, rimMat);
    rim.rotation.x = Math.PI / 2;
    rim.position.y = 0;
    scene.add(rim);

    // 4. Meja Kasir (Modern Cashier Counter Desk)
    const counterGroup = new THREE.Group();

    // Main Desk Body (charcoal matte with wood grain look)
    const deskBodyGeo = new THREE.BoxGeometry(1.5, 0.92, 0.65);
    const deskBodyMat = new THREE.MeshStandardMaterial({
      color: 0x1e293b,
      roughness: 0.6,
      metalness: 0.1,
    });
    const deskBody = new THREE.Mesh(deskBodyGeo, deskBodyMat);
    deskBody.position.set(0, 0.46, 0);
    deskBody.castShadow = true;
    deskBody.receiveShadow = true;
    counterGroup.add(deskBody);

    // Countertop (White engineered quartz)
    const topGeo = new THREE.BoxGeometry(1.58, 0.06, 0.72);
    const topMat = new THREE.MeshStandardMaterial({
      color: 0xf8fafc,
      roughness: 0.2,
      metalness: 0.05,
    });
    const top = new THREE.Mesh(topGeo, topMat);
    top.position.set(0, 0.95, 0);
    top.castShadow = true;
    top.receiveShadow = true;
    counterGroup.add(top);

    // Front Red Accent Stripe & Badge
    const stripeGeo = new THREE.BoxGeometry(1.51, 0.08, 0.02);
    const stripeMat = new THREE.MeshStandardMaterial({
      color: 0xdc2626,
      roughness: 0.3,
    });
    const stripe = new THREE.Mesh(stripeGeo, stripeMat);
    stripe.position.set(0, 0.72, 0.33);
    counterGroup.add(stripe);

    // Cash Drawer beneath counter
    const drawerGeo = new THREE.BoxGeometry(0.48, 0.14, 0.02);
    const drawerMat = new THREE.MeshStandardMaterial({ color: 0x334155, metalness: 0.4 });
    const drawer = new THREE.Mesh(drawerGeo, drawerMat);
    drawer.position.set(-0.35, 0.78, -0.33);
    counterGroup.add(drawer);

    const handleGeo = new THREE.CylinderGeometry(0.01, 0.01, 0.15, 8);
    const handleMat = new THREE.MeshStandardMaterial({ color: 0xe2e8f0, metalness: 0.8 });
    const handle = new THREE.Mesh(handleGeo, handleMat);
    handle.rotation.z = Math.PI / 2;
    handle.position.set(-0.35, 0.78, -0.345);
    counterGroup.add(handle);

    // 5. Equipment on Counter
    // POS All-In-One Touchscreen
    const posStandGeo = new THREE.CylinderGeometry(0.02, 0.03, 0.2, 12);
    const posStandMat = new THREE.MeshStandardMaterial({ color: 0x0f172a, metalness: 0.8 });
    const posStand = new THREE.Mesh(posStandGeo, posStandMat);
    posStand.position.set(-0.3, 1.05, 0.05);
    counterGroup.add(posStand);

    const posScreenGeo = new THREE.BoxGeometry(0.38, 0.28, 0.02);
    const posScreenMat = new THREE.MeshStandardMaterial({
      map: createPosScreenTexture(),
      roughness: 0.2,
      emissive: new THREE.Color(0x1e293b),
      emissiveIntensity: 0.35,
    });
    const posScreen = new THREE.Mesh(posScreenGeo, posScreenMat);
    posScreen.position.set(-0.3, 1.18, 0.05);
    posScreen.rotation.x = -0.25; // Angled toward cashier
    posScreen.castShadow = true;
    counterGroup.add(posScreen);

    // Barcode Scanner & Cradle
    const scannerBaseGeo = new THREE.BoxGeometry(0.08, 0.04, 0.1);
    const scannerMat = new THREE.MeshStandardMaterial({ color: 0x0284c7 });
    const scannerBase = new THREE.Mesh(scannerBaseGeo, scannerMat);
    scannerBase.position.set(-0.02, 0.99, 0.08);
    counterGroup.add(scannerBase);

    // Thermal Receipt Printer
    const printerGeo = new THREE.BoxGeometry(0.14, 0.12, 0.15);
    const printerMat = new THREE.MeshStandardMaterial({ color: 0x0f172a, metalness: 0.4 });
    const printer = new THREE.Mesh(printerGeo, printerMat);
    printer.position.set(-0.58, 1.04, 0.05);
    printer.castShadow = true;
    counterGroup.add(printer);

    // Paper receipt sticking out
    const paperGeo = new THREE.PlaneGeometry(0.08, 0.08);
    const paperMat = new THREE.MeshBasicMaterial({ color: 0xffffff, side: THREE.DoubleSide });
    const paper = new THREE.Mesh(paperGeo, paperMat);
    paper.position.set(-0.58, 1.14, 0.06);
    paper.rotation.x = -0.3;
    counterGroup.add(paper);

    // QRIS Acrylic Stand (Facing customer)
    const qrisGeo = new THREE.BoxGeometry(0.12, 0.16, 0.01);
    const qrisMat = new THREE.MeshStandardMaterial({
      map: createQrisTexture(),
      roughness: 0.1,
    });
    const qris = new THREE.Mesh(qrisGeo, qrisMat);
    qris.position.set(0.25, 1.06, 0.12);
    qris.rotation.x = 0.2; // Tilted toward customer
    qris.castShadow = true;
    counterGroup.add(qris);

    // Chrome Desk Service Bell (Interactive!)
    const bellGroup = new THREE.Group();
    const bellBaseGeo = new THREE.CylinderGeometry(0.05, 0.055, 0.015, 16);
    const bellBaseMat = new THREE.MeshStandardMaterial({ color: 0x1e293b, metalness: 0.8 });
    const bellBase = new THREE.Mesh(bellBaseGeo, bellBaseMat);
    bellGroup.add(bellBase);

    const bellDomeGeo = new THREE.SphereGeometry(0.045, 16, 16, 0, Math.PI * 2, 0, Math.PI / 2);
    const bellDomeMat = new THREE.MeshStandardMaterial({
      color: 0xfacc15,
      metalness: 0.95,
      roughness: 0.15,
    });
    const bellDome = new THREE.Mesh(bellDomeGeo, bellDomeMat);
    bellDome.position.y = 0.01;
    bellGroup.add(bellDome);

    const bellPinGeo = new THREE.CylinderGeometry(0.006, 0.006, 0.025, 8);
    const bellPinMat = new THREE.MeshStandardMaterial({ color: 0xffffff, metalness: 0.9 });
    const bellPin = new THREE.Mesh(bellPinGeo, bellPinMat);
    bellPin.position.y = 0.055;
    bellGroup.add(bellPin);

    bellGroup.position.set(0.48, 0.98, 0.12);
    bellMeshRef.current = bellGroup;
    counterGroup.add(bellGroup);

    // Items on counter being purchased:
    // 1. Dulux Paint Can
    const paintGeo = new THREE.CylinderGeometry(0.11, 0.11, 0.22, 24);
    const paintMat = new THREE.MeshStandardMaterial({
      map: createPaintCanTexture(),
      roughness: 0.3,
      metalness: 0.2,
    });
    const paintCan = new THREE.Mesh(paintGeo, paintMat);
    paintCan.position.set(0.08, 1.09, -0.05);
    paintCan.castShadow = true;
    counterGroup.add(paintCan);

    // 2. Miniature Cement Sack next to the counter
    const sackGeo = new THREE.BoxGeometry(0.32, 0.45, 0.2);
    const sackMat = new THREE.MeshStandardMaterial({ color: 0xd97706, roughness: 0.9 });
    const cementSack = new THREE.Mesh(sackGeo, sackMat);
    cementSack.position.set(0.82, 0.22, 0.1);
    cementSack.rotation.z = -0.08;
    cementSack.castShadow = true;
    counterGroup.add(cementSack);

    // Small potted succulent on the corner
    const potGeo = new THREE.CylinderGeometry(0.05, 0.04, 0.08, 12);
    const potMat = new THREE.MeshStandardMaterial({ color: 0xef4444 });
    const pot = new THREE.Mesh(potGeo, potMat);
    pot.position.set(-0.62, 1.02, -0.2);
    counterGroup.add(pot);

    const plantGeo = new THREE.DodecahedronGeometry(0.05);
    const plantMat = new THREE.MeshStandardMaterial({ color: 0x22c55e, roughness: 0.4 });
    const plant = new THREE.Mesh(plantGeo, plantMat);
    plant.position.set(-0.62, 1.08, -0.2);
    counterGroup.add(plant);

    scene.add(counterGroup);

    // 6. Kasir (Cashier Character - Mbak Siti behind counter)
    const cashierGroup = new THREE.Group();
    cashierGroup.position.set(-0.15, 0, -0.65);

    // Shoes & Pants
    const cLegsGeo = new THREE.BoxGeometry(0.3, 0.65, 0.18);
    const cLegsMat = new THREE.MeshStandardMaterial({ color: 0x1e293b });
    const cLegs = new THREE.Mesh(cLegsGeo, cLegsMat);
    cLegs.position.y = 0.32;
    cashierGroup.add(cLegs);

    // Shirt (Red Tokoku Rameh Polo)
    const cTorsoGeo = new THREE.BoxGeometry(0.36, 0.48, 0.22);
    const cTorsoMat = new THREE.MeshStandardMaterial({ color: 0xdc2626 });
    const cTorso = new THREE.Mesh(cTorsoGeo, cTorsoMat);
    cTorso.position.y = 0.88;
    cTorso.castShadow = true;
    cashierGroup.add(cTorso);

    // ID Badge
    const badgeGeo = new THREE.BoxGeometry(0.06, 0.08, 0.01);
    const badgeMat = new THREE.MeshStandardMaterial({ color: 0xffffff });
    const badge = new THREE.Mesh(badgeGeo, badgeMat);
    badge.position.set(0.09, 0.95, 0.115);
    cashierGroup.add(badge);

    // Head with neat hair/cap
    const cHeadGroup = new THREE.Group();
    cHeadGroup.position.set(0, 1.25, 0);

    const cHeadGeo = new THREE.SphereGeometry(0.12, 16, 16);
    const skinMat = new THREE.MeshStandardMaterial({ color: 0xfbd0b0, roughness: 0.5 });
    const cHead = new THREE.Mesh(cHeadGeo, skinMat);
    cHeadGroup.add(cHead);

    const hairGeo = new THREE.SphereGeometry(0.13, 16, 16, 0, Math.PI * 2, 0, Math.PI / 1.7);
    const hairMat = new THREE.MeshStandardMaterial({ color: 0x1c1917 });
    const hair = new THREE.Mesh(hairGeo, hairMat);
    hair.rotation.x = -0.2;
    cHeadGroup.add(hair);

    cashierHeadRef.current = cHeadGroup;
    cashierGroup.add(cHeadGroup);

    // Arms
    // Left arm resting near POS screen
    const lArmGeo = new THREE.BoxGeometry(0.09, 0.38, 0.09);
    const lArm = new THREE.Mesh(lArmGeo, cTorsoMat);
    lArm.position.set(-0.24, 0.88, 0.12);
    lArm.rotation.x = 0.6;
    lArm.rotation.z = -0.2;
    cashierGroup.add(lArm);

    // Right arm holding scanner
    const rArmGroup = new THREE.Group();
    rArmGroup.position.set(0.24, 1.05, 0);

    const rArm = new THREE.Mesh(lArmGeo, cTorsoMat);
    rArm.position.set(0, -0.15, 0.12);
    rArm.rotation.x = 0.8;
    rArmGroup.add(rArm);

    // Handheld scanner in hand
    const gunGeo = new THREE.BoxGeometry(0.04, 0.06, 0.09);
    const gunMat = new THREE.MeshStandardMaterial({ color: 0x0284c7 });
    const gun = new THREE.Mesh(gunGeo, gunMat);
    gun.position.set(0, -0.28, 0.28);
    gun.rotation.x = 0.3;
    rArmGroup.add(gun);

    cashierArmRef.current = rArmGroup;
    cashierGroup.add(rArmGroup);

    scene.add(cashierGroup);

    // 7. Pelanggan (Customer Character - Pak Budi in front of counter)
    const customerGroup = new THREE.Group();
    customerGroup.position.set(0.12, 0, 0.82);
    customerGroup.rotation.y = Math.PI; // Facing counter

    // Pants & Shoes
    const pLegsGeo = new THREE.BoxGeometry(0.32, 0.68, 0.2);
    const pLegsMat = new THREE.MeshStandardMaterial({ color: 0x334155 });
    const pLegs = new THREE.Mesh(pLegsGeo, pLegsMat);
    pLegs.position.y = 0.34;
    customerGroup.add(pLegs);

    // Denim / Casual Polo Shirt
    const pTorsoGeo = new THREE.BoxGeometry(0.38, 0.52, 0.24);
    const pTorsoMat = new THREE.MeshStandardMaterial({ color: 0x2563eb });
    const pTorso = new THREE.Mesh(pTorsoGeo, pTorsoMat);
    pTorso.position.y = 0.94;
    pTorso.castShadow = true;
    customerGroup.add(pTorso);

    // Customer Head
    const pHeadGroup = new THREE.Group();
    pHeadGroup.position.set(0, 1.34, 0);

    const pHeadGeo = new THREE.SphereGeometry(0.13, 16, 16);
    const pSkinMat = new THREE.MeshStandardMaterial({ color: 0xe0ac69, roughness: 0.5 });
    const pHead = new THREE.Mesh(pHeadGeo, pSkinMat);
    pHeadGroup.add(pHead);

    const pHairGeo = new THREE.SphereGeometry(0.14, 16, 16, 0, Math.PI * 2, 0, Math.PI / 1.8);
    const pHairMat = new THREE.MeshStandardMaterial({ color: 0x292524 });
    const pHair = new THREE.Mesh(pHairGeo, pHairMat);
    pHair.rotation.x = -0.15;
    pHeadGroup.add(pHair);

    customerHeadRef.current = pHeadGroup;
    customerGroup.add(pHeadGroup);

    // Arms
    // Right arm holding smartphone (for QRIS scan)
    const phoneArmGeo = new THREE.BoxGeometry(0.1, 0.38, 0.1);
    const cpArm = new THREE.Mesh(phoneArmGeo, pTorsoMat);
    cpArm.position.set(-0.25, 0.92, 0.16);
    cpArm.rotation.x = 0.9;
    customerGroup.add(cpArm);

    // Smartphone
    const phoneGeo = new THREE.BoxGeometry(0.06, 0.11, 0.01);
    const phoneMat = new THREE.MeshStandardMaterial({
      color: 0x0f172a,
      emissive: new THREE.Color(0x38bdf8),
      emissiveIntensity: 0.4,
    });
    const phone = new THREE.Mesh(phoneGeo, phoneMat);
    phone.position.set(-0.25, 1.05, 0.32);
    phone.rotation.x = 0.5;
    customerGroup.add(phone);

    // Left arm relaxed by side
    const lArmCust = new THREE.Mesh(phoneArmGeo, pTorsoMat);
    lArmCust.position.set(0.24, 0.88, 0);
    customerGroup.add(lArmCust);

    scene.add(customerGroup);

    // 8. Minimalist Floating Wall Shelf Behind Cashier
    const shelfGeo = new THREE.BoxGeometry(1.2, 0.04, 0.22);
    const shelfMat = new THREE.MeshStandardMaterial({ color: 0xb45309 });
    const shelf = new THREE.Mesh(shelfGeo, shelfMat);
    shelf.position.set(0, 1.45, -1.25);
    scene.add(shelf);

    // 2 small paint cans on shelf
    const sPaintGeo = new THREE.CylinderGeometry(0.07, 0.07, 0.14, 16);
    const sPaintMat1 = new THREE.MeshStandardMaterial({ color: 0xdc2626 });
    const sPaint1 = new THREE.Mesh(sPaintGeo, sPaintMat1);
    sPaint1.position.set(-0.35, 1.54, -1.25);
    scene.add(sPaint1);

    const sPaintMat2 = new THREE.MeshStandardMaterial({ color: 0x2563eb });
    const sPaint2 = new THREE.Mesh(sPaintGeo, sPaintMat2);
    sPaint2.position.set(-0.18, 1.54, -1.25);
    scene.add(sPaint2);

    // Small red toolbox on shelf
    const toolGeo = new THREE.BoxGeometry(0.28, 0.14, 0.15);
    const toolMat = new THREE.MeshStandardMaterial({ color: 0xb91c1c });
    const toolBox = new THREE.Mesh(toolGeo, toolMat);
    toolBox.position.set(0.28, 1.54, -1.25);
    scene.add(toolBox);

    // 9. Raycasting for interactive click on Bell or Desk
    const raycaster = new THREE.Raycaster();
    const mouse = new THREE.Vector2();

    const onPointerDown = (event) => {
      const rect = renderer.domElement.getBoundingClientRect();
      mouse.x = ((event.clientX - rect.left) / rect.width) * 2 - 1;
      mouse.y = -((event.clientY - rect.top) / rect.height) * 2 + 1;

      raycaster.setFromCamera(mouse, camera);
      const intersects = raycaster.intersectObjects([bellGroup, posScreen, paintCan], true);

      if (intersects.length > 0) {
        ringBell();
      }
    };

    renderer.domElement.addEventListener("pointerdown", onPointerDown);

    // 10. Animation Loop
    let animationFrameId;
    let clock = new THREE.Clock();

    const animate = () => {
      animationFrameId = requestAnimationFrame(animate);

      const elapsedTime = clock.getElapsedTime();

      // Subtle breathing idle animations
      if (cashierHeadRef.current) {
        cashierHeadRef.current.position.y = 1.25 + Math.sin(elapsedTime * 2) * 0.008;
      }
      if (cashierArmRef.current) {
        cashierArmRef.current.rotation.x = Math.sin(elapsedTime * 1.5) * 0.05;
      }
      if (customerHeadRef.current) {
        customerHeadRef.current.position.y = 1.34 + Math.sin(elapsedTime * 1.8 + 1) * 0.008;
      }

      controls.update();
      renderer.render(scene, camera);
    };

    animate();

    // 11. Responsive Resize
    const handleResize = () => {
      if (!container) return;
      const w = container.clientWidth;
      const h = container.clientHeight;
      camera.aspect = w / h;
      camera.updateProjectionMatrix();
      renderer.setSize(w, h);
    };

    window.addEventListener("resize", handleResize);

    return () => {
      cancelAnimationFrame(animationFrameId);
      window.removeEventListener("resize", handleResize);
      renderer.domElement.removeEventListener("pointerdown", onPointerDown);
      renderer.dispose();
      if (container.contains(renderer.domElement)) {
        container.removeChild(renderer.domElement);
      }
    };
  }, [ringBell]);

  const activeSpeech = speechDialogues[activeSpeechIndex];

  return (
    <div className={`relative w-full h-[360px] sm:h-[400px] rounded-2xl overflow-hidden bg-gradient-to-b from-slate-50 to-slate-100 border border-slate-200/80 shadow-inner select-none ${className}`}>
      {/* 3D Canvas Mount Point */}
      <div ref={mountRef} className="w-full h-full cursor-grab active:cursor-grabbing" />

      {/* Top Interactive Badge */}
      <div className="absolute top-3.5 left-3.5 z-10 flex items-center gap-2">
        <span className="inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-semibold bg-white/90 backdrop-blur-md text-slate-800 border border-slate-200 shadow-sm">
          <span className="w-2 h-2 rounded-full bg-emerald-500 animate-pulse" />
          Simulasi Kasir 3D
        </span>
      </div>

      {/* Floating Dynamic Speech Dialogue */}
      <div className="absolute top-3.5 right-3.5 left-auto max-w-[240px] sm:max-w-[270px] z-10 pointer-events-none transition-all duration-300">
        <div className={`p-2.5 rounded-xl backdrop-blur-md shadow-md text-xs leading-snug border transition-all ${
          activeSpeech.isCashier
            ? "bg-red-600/90 text-white border-red-500 rounded-tr-none"
            : "bg-slate-900/90 text-slate-100 border-slate-800 rounded-tl-none"
        }`}>
          <div className="flex items-center justify-between mb-1 opacity-80 text-[10px] font-semibold uppercase tracking-wider">
            <span>{activeSpeech.speaker}</span>
            <span>{activeSpeech.isCashier ? "Mbak Siti" : "Pak Budi"}</span>
          </div>
          <p className="font-medium">{activeSpeech.text}</p>
        </div>
      </div>

      {/* Notification Toast */}
      {showNotification && (
        <div className="absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 z-20 pointer-events-none animate-bounce">
          <div className="px-4 py-2 rounded-full bg-amber-500 text-white font-bold text-xs shadow-lg flex items-center gap-1.5">
            <Sparkles className="w-4 h-4 text-yellow-200" />
            {showNotification}
          </div>
        </div>
      )}

      {/* Bottom Floating Controls */}
      <div className="absolute bottom-3 left-3 right-3 z-10 flex items-center justify-between pointer-events-auto">
        {/* Left helper text */}
        <div className="hidden sm:flex items-center gap-1 text-[11px] text-slate-600 bg-white/80 backdrop-blur px-2.5 py-1 rounded-lg border border-slate-200/80 shadow-xs">
          <span>🖱️ Geser untuk putar</span>
        </div>

        {/* Right Action buttons */}
        <div className="flex items-center gap-1.5 ml-auto">
          <button
            onClick={ringBell}
            type="button"
            className="flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-red-600 hover:bg-red-700 text-white text-xs font-bold shadow-sm transition-all hover:scale-105 active:scale-95"
            title="Bunyikan Bel Kasir"
          >
            <Bell className="w-3.5 h-3.5" />
            <span>Pencet Bel</span>
            {bellRings > 0 && (
              <span className="w-4 h-4 rounded-full bg-white text-red-600 text-[10px] font-extrabold flex items-center justify-center">
                {bellRings}
              </span>
            )}
          </button>

          <button
            onClick={resetCamera}
            type="button"
            className="p-1.5 rounded-xl bg-white/90 hover:bg-white text-slate-700 hover:text-slate-900 border border-slate-200 shadow-sm transition-all hover:scale-105"
            title="Reset Sudut Pandang"
          >
            <RotateCcw className="w-4 h-4" />
          </button>

          <button
            onClick={toggleSound}
            type="button"
            className="p-1.5 rounded-xl bg-white/90 hover:bg-white text-slate-700 hover:text-slate-900 border border-slate-200 shadow-sm transition-all hover:scale-105"
            title={soundEnabled ? "Mute Suara" : "Aktifkan Suara"}
          >
            {soundEnabled ? <Volume2 className="w-4 h-4" /> : <VolumeX className="w-4 h-4 text-slate-600" />}
          </button>
        </div>
      </div>
    </div>
  );
}
