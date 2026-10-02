import React, { useState } from "react";
import { Link } from "react-router-dom";
import { ArrowLeft, LogIn, Sparkles, MessageCircle, HelpCircle } from "lucide-react";
import Store3DCanvas from "../components/store3d/Store3DCanvas";
import Store3DOverlay from "../components/store3d/Store3DOverlay";
import { STORE_ZONES } from "../components/store3d/storeData";

export default function Store3DPage() {
  const [currentZone, setCurrentZone] = useState(STORE_ZONES.OVERVIEW);
  const [isNight, setIsNight] = useState(false);
  const [simSpeed, setSimSpeed] = useState(1);
  const [hoveredItemId, setHoveredItemId] = useState(null);
  const [selectedItemId, setSelectedItemId] = useState(null);
  const [bubbles, setBubbles] = useState([]);
  const [showHelpGuide, setShowHelpGuide] = useState(false);

  return (
    <div className="w-screen h-screen overflow-hidden bg-slate-950 relative select-none">
      {/* Top Floating App Bar */}
      <header className="absolute top-0 left-0 right-0 z-30 p-4 pointer-events-none flex items-center justify-between">
        <div className="flex items-center gap-3 pointer-events-auto">
          <Link
            to="/"
            className="flex items-center gap-2 bg-slate-900/90 hover:bg-slate-800 text-white px-4 py-2.5 rounded-xl border border-slate-700/80 shadow-lg text-xs font-bold transition-all backdrop-blur-md active:scale-95"
          >
            <ArrowLeft className="w-4 h-4" />
            <span className="hidden sm:inline">Kembali ke Beranda</span>
          </Link>

          <button
            onClick={() => setShowHelpGuide(true)}
            className="flex items-center gap-1.5 bg-slate-900/90 hover:bg-slate-800 text-slate-300 hover:text-white px-3 py-2.5 rounded-xl border border-slate-700/80 shadow-lg text-xs font-semibold transition-all backdrop-blur-md"
          >
            <HelpCircle className="w-4 h-4 text-yellow-400" />
            <span className="hidden sm:inline">Panduan Belanja 3D</span>
          </button>
        </div>

        <div className="flex items-center gap-3 pointer-events-auto">
          <a
            href="https://wa.me/6285100549376?text=Halo%20Klampis%20Depo%2C%20saya%20sedang%20melihat%20toko%203D%20dan%20ingin%20tanya%20stok%20material"
            target="_blank"
            rel="noopener noreferrer"
            className="flex items-center gap-2 bg-emerald-600 hover:bg-emerald-700 text-white px-4 py-2.5 rounded-xl font-bold text-xs shadow-lg transition-all active:scale-95"
          >
            <MessageCircle className="w-4 h-4" />
            <span className="hidden sm:inline">WhatsApp Depo</span>
          </a>

          <Link
            to="/login"
            className="flex items-center gap-2 bg-slate-900/90 hover:bg-slate-800 text-white px-4 py-2.5 rounded-xl border border-slate-700/80 shadow-lg text-xs font-bold transition-all backdrop-blur-md"
          >
            <LogIn className="w-4 h-4 text-red-500" />
            <span className="hidden sm:inline">Masuk Kasir</span>
          </Link>
        </div>
      </header>

      {/* Main 3D Canvas */}
      <div className="w-full h-full">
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

      {/* Help Modal Guide */}
      {showHelpGuide && (
        <div className="absolute inset-0 bg-black/60 backdrop-blur-sm z-50 flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl shadow-2xl max-w-md w-full p-6 text-slate-800">
            <div className="flex items-center justify-between pb-3 border-b border-slate-100 mb-4">
              <div className="flex items-center gap-2">
                <Sparkles className="w-5 h-5 text-red-600" />
                <h3 className="font-black text-lg text-slate-900">
                  Cara Belanja di Toko 3D
                </h3>
              </div>
              <button
                onClick={() => setShowHelpGuide(false)}
                className="text-slate-400 hover:text-slate-600 text-lg font-bold"
              >
                ✕
              </button>
            </div>

            <div className="space-y-3.5 text-xs text-slate-600">
              <div className="flex items-start gap-3">
                <span className="w-6 h-6 rounded-full bg-red-100 text-red-600 font-bold flex items-center justify-center shrink-0">
                  1
                </span>
                <div>
                  <strong className="text-slate-800">Navigasi Kamera:</strong>{" "}
                  Gunakan klik kiri + seret mouse untuk memutar sudut pandang toko, scroll mouse untuk memperbesar/memperkecil, atau klik tombol zona di atas (Semen, Cat, Besi, Bata).
                </div>
              </div>

              <div className="flex items-start gap-3">
                <span className="w-6 h-6 rounded-full bg-red-100 text-red-600 font-bold flex items-center justify-center shrink-0">
                  2
                </span>
                <div>
                  <strong className="text-slate-800">Pilih Barang Material:</strong>{" "}
                  Arahkan kursor & klik langsung pada tumpukan semen, kaleng cat, rak besi beton, atau tumpukan hebel untuk membuka detail produk.
                </div>
              </div>

              <div className="flex items-start gap-3">
                <span className="w-6 h-6 rounded-full bg-red-100 text-red-600 font-bold flex items-center justify-center shrink-0">
                  3
                </span>
                <div>
                  <strong className="text-slate-800">Pesan via WhatsApp:</strong>{" "}
                  Masukkan ke keranjang belanja atau klik "Pesan WhatsApp" untuk langsung terhubung dengan admin Klampis Depo dengan format pesanan otomatis.
                </div>
              </div>
            </div>

            <button
              onClick={() => setShowHelpGuide(false)}
              className="mt-6 w-full py-3 bg-red-600 hover:bg-red-700 text-white font-bold rounded-xl text-xs shadow-lg transition-all"
            >
              Mulai Jelajahi Toko 3D Sekarang
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
