import React, { useState } from "react";
import { Maximize2, Sparkles, ArrowRight, Store, Truck, ShieldCheck } from "lucide-react";
import { Link } from "react-router-dom";
import Store3DCanvas from "./Store3DCanvas";
import Store3DOverlay from "./Store3DOverlay";
import { STORE_ZONES } from "./storeData";

export default function ThreeStoreSection() {
  const [currentZone, setCurrentZone] = useState(STORE_ZONES.OVERVIEW);
  const [isNight, setIsNight] = useState(false);
  const [simSpeed, setSimSpeed] = useState(1);
  const [hoveredItemId, setHoveredItemId] = useState(null);
  const [selectedItemId, setSelectedItemId] = useState(null);
  const [bubbles, setBubbles] = useState([]);

  return (
    <section className="py-16 bg-slate-900 text-white relative overflow-hidden">
      {/* Background ambient lighting */}
      <div className="absolute top-0 left-1/4 w-96 h-96 bg-red-600/10 rounded-full blur-3xl pointer-events-none" />
      <div className="absolute bottom-0 right-1/4 w-96 h-96 bg-blue-600/10 rounded-full blur-3xl pointer-events-none" />

      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 relative z-10">
        {/* Section Header */}
        <div className="flex flex-col md:flex-row md:items-end justify-between gap-6 mb-8">
          <div>
            <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full bg-red-500/10 border border-red-500/30 text-red-400 text-xs font-bold tracking-wide uppercase mb-3">
              <Sparkles className="w-3.5 h-3.5" />
              Interaktif 3D Toko Bahan Bangunan
            </div>
            <h2 className="text-3xl sm:text-4xl font-black text-white tracking-tight">
              Belanja Material Langsung di{" "}
              <span className="text-red-500">Toko 3D Klampis Depo</span>
            </h2>
            <p className="text-slate-400 text-sm sm:text-base mt-2 max-w-2xl">
              Lihat suasana toko fisik kami di Sukolilo Surabaya secara virtual. Klik tumpukan semen, kaleng cat, besi beton, dan bata untuk melihat harga & langsung pesan lewat WhatsApp!
            </p>
          </div>

          {/* Quick stats & Fullscreen CTA */}
          <div className="flex items-center gap-3">
            <Link
              to="/3d-store"
              className="inline-flex items-center gap-2 bg-gradient-to-r from-red-600 to-red-700 hover:from-red-500 hover:to-red-600 text-white px-5 py-2.5 rounded-xl font-bold text-xs sm:text-sm shadow-lg shadow-red-600/20 transition-all hover:scale-105"
            >
              <Maximize2 className="w-4 h-4" />
              Buka Layar Penuh (Full 3D)
              <ArrowRight className="w-4 h-4" />
            </Link>
          </div>
        </div>

        {/* 3D Canvas Box Container */}
        <div className="relative w-full h-[620px] sm:h-[700px] rounded-3xl overflow-hidden border border-slate-700 shadow-2xl bg-slate-950">
          <Store3DCanvas
            selectedZone={currentZone}
            isNight={isNight}
            simSpeed={simSpeed}
            onSelectItem={(productId) => setSelectedItemId(productId)}
            onHoverItem={(productId) => setHoveredItemId(productId)}
            onUpdateBubbles={(newBubbles) => setBubbles(newBubbles)}
          />

          <Store3DOverlay
            currentZone={currentZone}
            onChangeZone={(z) => setCurrentZone(z)}
            isNight={isNight}
            onToggleNight={() => setIsNight(!isNight)}
            simSpeed={simSpeed}
            onChangeSpeed={(spd) => setSimSpeed(spd)}
            hoveredItemId={hoveredItemId}
            selectedItemId={selectedItemId}
            onCloseSelected={() => setSelectedItemId(null)}
            onSelectItem={(productId) => setSelectedItemId(productId)}
            bubbles={bubbles}
          />
        </div>

        {/* Value Props Bar below 3D */}
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 mt-6">
          <div className="flex items-center gap-3 bg-slate-800/60 border border-slate-700/50 p-4 rounded-2xl">
            <div className="w-10 h-10 rounded-xl bg-red-500/10 text-red-400 flex items-center justify-center shrink-0">
              <Store className="w-5 h-5" />
            </div>
            <div>
              <div className="font-bold text-sm text-white">Stok Real-time di Depo</div>
              <div className="text-xs text-slate-400">Barang siap angkut langsung dari gudang Klampis</div>
            </div>
          </div>

          <div className="flex items-center gap-3 bg-slate-800/60 border border-slate-700/50 p-4 rounded-2xl">
            <div className="w-10 h-10 rounded-xl bg-yellow-500/10 text-yellow-400 flex items-center justify-center shrink-0">
              <Truck className="w-5 h-5" />
            </div>
            <div>
              <div className="font-bold text-sm text-white">Kirim Cepat Hari yang Sama</div>
              <div className="text-xs text-slate-400">Armada pick-up siap meluncur ke proyek Surabaya</div>
            </div>
          </div>

          <div className="flex items-center gap-3 bg-slate-800/60 border border-slate-700/50 p-4 rounded-2xl">
            <div className="w-10 h-10 rounded-xl bg-emerald-500/10 text-emerald-400 flex items-center justify-center shrink-0">
              <ShieldCheck className="w-5 h-5" />
            </div>
            <div>
              <div className="font-bold text-sm text-white">Harga Jujur & Bersertifikat</div>
              <div className="text-xs text-slate-400">Besi SNI, semen asli pabrik, nota resmi transaksi</div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
