import React, { useState } from "react";
import {
  ShoppingBag,
  X,
  Plus,
  Minus,
  MessageCircle,
  Sun,
  Moon,
  Volume2,
  VolumeX,
  Compass,
  CheckCircle,
  FastForward,
} from "lucide-react";
import {
  STORE_ZONES,
  BUILDING_MATERIALS,
  createWhatsAppOrderLink,
  createSingleItemOrderLink,
} from "./storeData";
import { soundFX } from "./audioEffects";

export default function Store3DOverlay({
  currentZone,
  onChangeZone,
  isNight,
  onToggleNight,
  simSpeed,
  onChangeSpeed,
  hoveredItemId,
  selectedItemId,
  onCloseSelected,
  onSelectItem,
  bubbles = [],
}) {
  const [cart, setCart] = useState([]);
  const [isCartOpen, setIsCartOpen] = useState(false);
  const [soundEnabled, setSoundEnabled] = useState(true);
  const [selectedQty, setSelectedQty] = useState(1);
  const [justAddedNotification, setJustAddedNotification] = useState(null);

  // Find currently selected product
  const activeProduct = BUILDING_MATERIALS.find((m) => m.id === selectedItemId);
  const hoveredProduct = BUILDING_MATERIALS.find((m) => m.id === hoveredItemId);

  const toggleSound = () => {
    const nextState = soundFX.toggle();
    setSoundEnabled(nextState);
    if (nextState) soundFX.playClick();
  };

  const handleAddToCart = (product, qty) => {
    soundFX.playCashRegister();
    setCart((prev) => {
      const existing = prev.find((item) => item.id === product.id);
      if (existing) {
        return prev.map((item) =>
          item.id === product.id ? { ...item, qty: item.qty + qty } : item
        );
      }
      return [...prev, { ...product, qty }];
    });

    setJustAddedNotification(`${qty}x ${product.name} dimasukkan ke keranjang!`);
    setTimeout(() => setJustAddedNotification(null), 3000);
  };

  const handleUpdateCartQty = (id, delta) => {
    soundFX.playClick();
    setCart((prev) =>
      prev
        .map((item) => {
          if (item.id === id) {
            const nextQty = item.qty + delta;
            return nextQty > 0 ? { ...item, qty: nextQty } : null;
          }
          return item;
        })
        .filter(Boolean)
    );
  };

  const cartTotal = cart.reduce((sum, item) => sum + item.price * item.qty, 0);
  const cartItemCount = cart.reduce((sum, item) => sum + item.qty, 0);

  return (
    <div className="absolute inset-0 pointer-events-none select-none overflow-hidden z-20">
      {/* 1. TOP HEADER & ZONE SELECTOR BAR */}
      <div className="absolute top-4 left-4 right-4 flex flex-col md:flex-row items-start md:items-center justify-between gap-3 pointer-events-auto">
        {/* Brand Pill */}
        <div className="flex items-center gap-2.5 bg-slate-900/80 backdrop-blur-md px-3.5 py-2 rounded-xl border border-slate-700/60 shadow-lg text-white">
          <div className="w-8 h-8 rounded-lg bg-red-600 flex items-center justify-center font-black text-sm shadow-md">
            KD
          </div>
          <div>
            <div className="text-xs font-black tracking-wider uppercase text-yellow-400">
              Klampis Depo 3D
            </div>
            <div className="text-[11px] text-slate-300 font-medium">
              Simulasi Toko & Belanja Material
            </div>
          </div>
        </div>

        {/* Zone Buttons (Horizontal Scrollable) */}
        <div className="flex items-center gap-1.5 overflow-x-auto max-w-full pb-1 md:pb-0 scrollbar-none bg-slate-900/70 backdrop-blur-md p-1.5 rounded-xl border border-slate-700/60 shadow-lg">
          {Object.values(STORE_ZONES).map((z) => {
            const isSelected = currentZone?.id === z.id;
            return (
              <button
                key={z.id}
                onClick={() => {
                  soundFX.playClick();
                  onChangeZone(z);
                }}
                className={`whitespace-nowrap px-3 py-1.5 rounded-lg text-xs font-semibold transition-all ${
                  isSelected
                    ? "bg-red-600 text-white shadow-md scale-105"
                    : "text-slate-300 hover:text-white hover:bg-slate-800/80"
                }`}
              >
                {z.name}
              </button>
            );
          })}
        </div>

        {/* Quick Tools (Day/Night, Sound, Speed, Cart) */}
        <div className="flex items-center gap-2 self-end md:self-auto">
          {/* Simulation Speed */}
          <button
            onClick={() => {
              soundFX.playClick();
              const next = simSpeed === 1 ? 2 : simSpeed === 2 ? 0.5 : 1;
              onChangeSpeed(next);
            }}
            title="Kecepatan Simulasi"
            className="flex items-center gap-1 bg-slate-900/80 backdrop-blur-md px-2.5 py-2 rounded-xl border border-slate-700/60 shadow-lg text-slate-200 hover:text-yellow-400 text-xs font-bold transition-all"
          >
            <FastForward className="w-4 h-4 text-yellow-400" />
            <span>{simSpeed}x</span>
          </button>

          {/* Day / Night Toggle */}
          <button
            onClick={() => {
              soundFX.playClick();
              onToggleNight();
            }}
            title={isNight ? "Beralih ke Siang" : "Beralih ke Malam"}
            className="p-2 rounded-xl bg-slate-900/80 backdrop-blur-md border border-slate-700/60 shadow-lg text-slate-200 hover:text-amber-400 transition-all"
          >
            {isNight ? (
              <Sun className="w-4 h-4 text-amber-400" />
            ) : (
              <Moon className="w-4 h-4 text-slate-300" />
            )}
          </button>

          {/* Sound Toggle */}
          <button
            onClick={toggleSound}
            title={soundEnabled ? "Mute Efek Suara" : "Nyalakan Efek Suara"}
            className="p-2 rounded-xl bg-slate-900/80 backdrop-blur-md border border-slate-700/60 shadow-lg text-slate-200 hover:text-white transition-all"
          >
            {soundEnabled ? (
              <Volume2 className="w-4 h-4 text-green-400" />
            ) : (
              <VolumeX className="w-4 h-4 text-red-400" />
            )}
          </button>

          {/* Floating Cart Button */}
          <button
            onClick={() => {
              soundFX.playClick();
              setIsCartOpen(true);
            }}
            className="relative flex items-center gap-2 bg-red-600 hover:bg-red-700 px-3.5 py-2 rounded-xl text-white font-bold text-xs shadow-lg transition-all active:scale-95"
          >
            <ShoppingBag className="w-4 h-4" />
            <span className="hidden sm:inline">Keranjang</span>
            {cartItemCount > 0 && (
              <span className="bg-yellow-400 text-slate-900 px-1.5 py-0.2 rounded-full text-[10px] font-black animate-pulse">
                {cartItemCount}
              </span>
            )}
          </button>
        </div>
      </div>

      {/* 2. ADDED TO CART TOAST NOTIFICATION */}
      {justAddedNotification && (
        <div className="absolute top-24 left-1/2 -translate-x-1/2 pointer-events-auto bg-emerald-600 text-white px-5 py-2.5 rounded-full shadow-2xl flex items-center gap-2 text-xs font-bold border border-emerald-400 animate-bounce">
          <CheckCircle className="w-4 h-4 text-yellow-300" />
          {justAddedNotification}
        </div>
      )}

      {/* 3. 3D SPEECH BUBBLES FOR CHARACTERS */}
      {bubbles.map((b) => (
        <div
          key={b.id}
          style={{
            left: `${b.screenX}px`,
            top: `${b.screenY}px`,
            transform: "translate(-50%, -100%)",
          }}
          className="absolute pointer-events-none transition-all duration-100 ease-out"
        >
          <div className="bg-white/95 backdrop-blur-md text-slate-800 p-2.5 rounded-xl shadow-xl border border-slate-200/80 max-w-[220px] text-xs">
            <div className="flex items-center gap-1.5 mb-1">
              <span className="text-sm">{b.avatar}</span>
              <span className="font-bold text-[11px] text-slate-900">
                {b.name}
              </span>
              <span className="text-[9px] px-1.5 py-0.5 rounded bg-slate-100 text-slate-500 font-semibold ml-auto">
                {b.role}
              </span>
            </div>
            <p className="text-[11.5px] leading-snug text-slate-700 italic">
              "{b.text}"
            </p>
          </div>
          {/* Pointer caret */}
          <div className="w-2.5 h-2.5 bg-white rotate-45 mx-auto -mt-1 shadow-md border-r border-b border-slate-200" />
        </div>
      ))}

      {/* 4. HOVER PRODUCT QUICK TOOLTIP */}
      {hoveredProduct && !activeProduct && (
        <div className="absolute bottom-6 left-1/2 -translate-x-1/2 pointer-events-none bg-slate-900/90 backdrop-blur-md text-white px-4 py-2.5 rounded-2xl border border-slate-700 shadow-2xl flex items-center gap-3 animate-fade-in">
          <div className="w-3 h-3 rounded-full bg-emerald-400 animate-ping" />
          <div className="flex flex-col">
            <span className="font-bold text-sm text-yellow-300">
              {hoveredProduct.name}
            </span>
            <span className="text-xs text-slate-300">
              Rp {hoveredProduct.price.toLocaleString("id-ID")} / {hoveredProduct.unit} •{" "}
              <span className="text-emerald-400 font-semibold">Klik untuk beli</span>
            </span>
          </div>
        </div>
      )}

      {/* 5. BOTTOM CONTROL HINT */}
      <div className="absolute bottom-4 left-4 hidden md:flex items-center gap-2 bg-slate-900/60 backdrop-blur-md px-3 py-1.5 rounded-lg text-[11px] text-slate-300 border border-slate-800">
        <Compass className="w-3.5 h-3.5 text-yellow-400" />
        <span>Tahan klik kiri & seret untuk putar kamera • Scroll untuk zoom</span>
      </div>

      {/* 6. PRODUCT DETAIL MODAL (WHEN A 3D MATERIAL IS CLICKED) */}
      {activeProduct && (
        <div className="absolute inset-0 bg-black/40 backdrop-blur-sm flex items-center justify-center p-4 pointer-events-auto z-40 animate-fade-in">
          <div className="bg-white rounded-2xl shadow-2xl border border-slate-200 w-full max-w-md overflow-hidden animate-scale-up">
            {/* Header with Product Color Banner */}
            <div className="bg-gradient-to-r from-red-600 to-red-700 text-white p-5 relative">
              <button
                onClick={() => {
                  soundFX.playClick();
                  onCloseSelected();
                  setSelectedQty(1);
                }}
                className="absolute top-4 right-4 text-white/80 hover:text-white bg-black/20 hover:bg-black/30 p-1.5 rounded-full transition-all"
              >
                <X className="w-5 h-5" />
              </button>

              <div className="inline-block bg-yellow-400 text-slate-900 text-[10px] font-black uppercase px-2 py-0.5 rounded-md mb-2">
                {activeProduct.badge || activeProduct.category}
              </div>

              <h3 className="text-xl font-black leading-tight">
                {activeProduct.name}
              </h3>
              <p className="text-xs text-red-100 font-medium mt-1">
                Brand: {activeProduct.brand} • Ready Stock di Klampis Depo
              </p>
            </div>

            {/* Content Body */}
            <div className="p-5 space-y-4 text-slate-800">
              <div className="flex items-baseline justify-between border-b border-slate-100 pb-3">
                <span className="text-xs font-semibold text-slate-500 uppercase tracking-wider">
                  Harga Resmi
                </span>
                <div className="text-right">
                  <span className="text-2xl font-black text-red-600">
                    Rp {activeProduct.price.toLocaleString("id-ID")}
                  </span>
                  <span className="text-xs text-slate-500 font-medium">
                    {" "}
                    / {activeProduct.unit}
                  </span>
                </div>
              </div>

              <p className="text-xs text-slate-600 leading-relaxed">
                {activeProduct.description}
              </p>

              {/* Specs Pills */}
              {activeProduct.specs && (
                <div className="space-y-1.5">
                  <span className="text-[11px] font-bold text-slate-700 uppercase tracking-wider">
                    Spesifikasi:
                  </span>
                  <div className="grid grid-cols-2 gap-1.5">
                    {activeProduct.specs.map((spec, i) => (
                      <div
                        key={i}
                        className="bg-slate-50 border border-slate-200/80 rounded-lg px-2.5 py-1 text-[11px] text-slate-700"
                      >
                        ✓ {spec}
                      </div>
                    ))}
                  </div>
                </div>
              )}

              {/* Quantity Selector */}
              <div className="bg-slate-50 p-3 rounded-xl border border-slate-200 flex items-center justify-between">
                <span className="text-xs font-bold text-slate-700">
                  Jumlah Pesanan ({activeProduct.unit}):
                </span>
                <div className="flex items-center gap-3">
                  <button
                    onClick={() => {
                      soundFX.playClick();
                      setSelectedQty(Math.max(1, selectedQty - 1));
                    }}
                    className="w-8 h-8 rounded-lg bg-white border border-slate-300 text-slate-700 flex items-center justify-center font-bold hover:bg-slate-100 active:scale-95"
                  >
                    <Minus className="w-3.5 h-3.5" />
                  </button>
                  <span className="text-base font-black w-8 text-center text-slate-900">
                    {selectedQty}
                  </span>
                  <button
                    onClick={() => {
                      soundFX.playClick();
                      setSelectedQty(selectedQty + 1);
                    }}
                    className="w-8 h-8 rounded-lg bg-white border border-slate-300 text-slate-700 flex items-center justify-center font-bold hover:bg-slate-100 active:scale-95"
                  >
                    <Plus className="w-3.5 h-3.5" />
                  </button>
                </div>
              </div>

              {/* Total Calculation */}
              <div className="flex items-center justify-between text-xs font-bold text-slate-600 px-1">
                <span>Subtotal ({selectedQty} {activeProduct.unit}):</span>
                <span className="text-base font-black text-slate-900">
                  Rp {(activeProduct.price * selectedQty).toLocaleString("id-ID")}
                </span>
              </div>

              {/* Action Buttons */}
              <div className="grid grid-cols-2 gap-2.5 pt-2">
                <button
                  onClick={() => {
                    handleAddToCart(activeProduct, selectedQty);
                    onCloseSelected();
                    setSelectedQty(1);
                  }}
                  className="flex items-center justify-center gap-2 bg-slate-900 hover:bg-slate-800 text-white font-bold py-3 px-4 rounded-xl text-xs transition-all shadow-md active:scale-95"
                >
                  <ShoppingBag className="w-4 h-4 text-yellow-400" />
                  + Keranjang
                </button>

                <a
                  href={createSingleItemOrderLink(activeProduct, selectedQty)}
                  target="_blank"
                  rel="noopener noreferrer"
                  onClick={() => soundFX.playCashRegister()}
                  className="flex items-center justify-center gap-2 bg-emerald-600 hover:bg-emerald-700 text-white font-bold py-3 px-4 rounded-xl text-xs transition-all shadow-md active:scale-95"
                >
                  <MessageCircle className="w-4 h-4" />
                  Pesan WhatsApp
                </a>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* 7. SHOPPING CART DRAWER */}
      {isCartOpen && (
        <div className="absolute inset-0 bg-black/50 backdrop-blur-sm flex justify-end pointer-events-auto z-50 animate-fade-in">
          <div className="bg-white w-full max-w-md h-full flex flex-col shadow-2xl animate-slide-left">
            {/* Drawer Header */}
            <div className="p-4 border-b border-slate-200 flex items-center justify-between bg-slate-50">
              <div className="flex items-center gap-2">
                <div className="w-8 h-8 rounded-lg bg-red-600 text-white flex items-center justify-center">
                  <ShoppingBag className="w-4 h-4" />
                </div>
                <div>
                  <h4 className="font-bold text-slate-900 text-sm">
                    Keranjang Belanja Toko 3D
                  </h4>
                  <p className="text-[11px] text-slate-500">
                    {cart.length} jenis material terpilih
                  </p>
                </div>
              </div>
              <button
                onClick={() => setIsCartOpen(false)}
                className="p-2 text-slate-400 hover:text-slate-600 rounded-lg hover:bg-slate-200/50"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            {/* Items List */}
            <div className="flex-1 overflow-y-auto p-4 space-y-3">
              {cart.length === 0 ? (
                <div className="h-full flex flex-col items-center justify-center text-center p-6 text-slate-400">
                  <ShoppingBag className="w-12 h-12 mb-3 stroke-[1.5] text-slate-300" />
                  <p className="text-sm font-semibold text-slate-700">
                    Keranjang Masih Kosong
                  </p>
                  <p className="text-xs text-slate-500 mt-1 max-w-xs">
                    Klik barang-barang di dalam toko 3D (semen, cat, besi, bata) untuk memasukkan ke keranjang belanja Anda.
                  </p>
                </div>
              ) : (
                cart.map((item) => (
                  <div
                    key={item.id}
                    className="p-3 bg-slate-50 border border-slate-200 rounded-xl flex items-center justify-between gap-3"
                  >
                    <div className="flex-1 min-w-0">
                      <h5 className="font-bold text-xs text-slate-900 truncate">
                        {item.name}
                      </h5>
                      <p className="text-[11px] text-slate-500 mt-0.5">
                        Rp {item.price.toLocaleString("id-ID")} / {item.unit}
                      </p>
                      <p className="text-xs font-bold text-red-600 mt-1">
                        Subtotal: Rp {(item.price * item.qty).toLocaleString("id-ID")}
                      </p>
                    </div>

                    <div className="flex items-center gap-2">
                      <button
                        onClick={() => handleUpdateCartQty(item.id, -1)}
                        className="w-7 h-7 rounded-lg bg-white border border-slate-300 flex items-center justify-center text-slate-700 hover:bg-slate-100"
                      >
                        <Minus className="w-3 h-3" />
                      </button>
                      <span className="text-xs font-bold w-6 text-center text-slate-800">
                        {item.qty}
                      </span>
                      <button
                        onClick={() => handleUpdateCartQty(item.id, 1)}
                        className="w-7 h-7 rounded-lg bg-white border border-slate-300 flex items-center justify-center text-slate-700 hover:bg-slate-100"
                      >
                        <Plus className="w-3 h-3" />
                      </button>
                    </div>
                  </div>
                ))
              )}
            </div>

            {/* Footer & WhatsApp Checkout */}
            {cart.length > 0 && (
              <div className="p-4 border-t border-slate-200 bg-slate-50 space-y-3">
                <div className="flex items-center justify-between">
                  <span className="text-xs font-semibold text-slate-600">
                    Total Estimasi Material:
                  </span>
                  <span className="text-xl font-black text-red-600">
                    Rp {cartTotal.toLocaleString("id-ID")}
                  </span>
                </div>

                <a
                  href={createWhatsAppOrderLink(cart)}
                  target="_blank"
                  rel="noopener noreferrer"
                  onClick={() => soundFX.playCashRegister()}
                  className="w-full flex items-center justify-center gap-2 bg-emerald-600 hover:bg-emerald-700 text-white font-bold py-3.5 px-4 rounded-xl text-sm shadow-lg transition-all active:scale-95"
                >
                  <MessageCircle className="w-5 h-5" />
                  Kirim Pesanan ke WhatsApp Klampis Depo
                </a>

                <p className="text-[11px] text-center text-slate-500">
                  Pesanan akan langsung ditangani oleh tim admin & kasir Klampis Depo.
                </p>
              </div>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
