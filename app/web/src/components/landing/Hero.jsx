import { motion } from "framer-motion";
import { MessageCircle, MapPin, LogIn, Sparkles } from "lucide-react";
import { Link } from "react-router-dom";

export default function Hero() {
  return (
    <div className="relative isolate pt-14 overflow-hidden bg-gray-50">
      {/* Background patterns */}
      <div className="absolute inset-0 z-0 opacity-5" 
           style={{ backgroundImage: 'radial-gradient(#e60012 0.5px, transparent 0.5px)', backgroundSize: '24px 24px' }}>
      </div>

      <div className="py-20 sm:py-28 lg:pb-36 relative z-10">
        <div className="mx-auto max-w-7xl px-6 lg:px-8">
          <div className="mx-auto max-w-3xl">
            <motion.div
              initial={{ opacity: 0, y: 10 }}
              animate={{ opacity: 1, y: 0 }}
              className="mb-8 flex"
            >
              <div className="flex items-center gap-2 rounded-full px-4 py-1.5 text-sm font-semibold text-red-700 ring-1 ring-red-200 bg-red-50">
                <MapPin className="w-4 h-4 text-red-600" />
                Jl. Klampis Harapan No. G-168, Sukolilo, Surabaya
              </div>
            </motion.div>

            <motion.h1
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.1 }}
              className="text-4xl font-extrabold tracking-tight text-gray-900 sm:text-6xl leading-[1.15]"
            >
              Toko Bangunan Surabaya{" "}
              <span className="text-red-600">
                Terpercaya & Hemat.
              </span>
            </motion.h1>

            <motion.p
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.2 }}
              className="mt-6 text-lg leading-8 text-gray-600 max-w-2xl"
            >
              Bangun rumah jadi lebih mudah. Klampis Depo siap kirim semen, pasir, cat, atau besi langsung ke lokasi Anda. Harga jujur, barang ready, pengiriman cepat di hari yang sama.
            </motion.p>

            <motion.div
              initial={{ opacity: 0, y: 20 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ delay: 0.3 }}
              className="mt-10 flex flex-col sm:flex-row items-center gap-4"
            >
              <a
                href="https://wa.me/6285100549376"
                target="_blank"
                rel="noopener noreferrer"
                className="w-full sm:w-auto flex items-center justify-center gap-3 rounded-lg bg-red-600 px-7 py-3 text-base font-bold text-white shadow-sm hover:bg-red-700 transition-all focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-red-600 focus-visible:ring-offset-2 min-h-[44px]"
              >
                <MessageCircle className="w-5 h-5" />
                Pesan Lewat WhatsApp
              </a>
              <Link
                to="/3d-store"
                className="w-full sm:w-auto flex items-center justify-center gap-2 rounded-lg bg-slate-900 px-6 py-3 text-base font-bold text-white shadow-md hover:bg-slate-800 transition-all hover:scale-105"
              >
                <Sparkles className="w-5 h-5 text-yellow-400" />
                Jelajahi Toko 3D
              </Link>
              <Link
                to="/login"
                className="w-full sm:w-auto flex items-center justify-center gap-2 rounded-lg border border-gray-300 bg-white px-7 py-3 text-base font-semibold text-gray-700 shadow-sm hover:bg-gray-50 hover:border-red-400 hover:text-red-600 transition-all"
              >
                <LogIn className="w-5 h-5" />
                Masuk Kasir
              </Link>
            </motion.div>
          </div>

          {/* Removed redundant stats as they are merged below */}
        </div>
      </div>
    </div>
  );
}
