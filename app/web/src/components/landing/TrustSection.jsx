import { motion } from "framer-motion";
import { Truck, MessageSquare, Store, Tag, Sparkles } from "lucide-react";
import CashierMini3D from "../store3d/CashierMini3D";

const trustPoints = [
  {
    icon: <Tag className="w-5 h-5 text-red-600" />,
    title: "Harga Jujur & Murah",
    desc: "Stok selalu ready dengan harga kompetitif dan transparan tanpa biaya tersembunyi.",
  },
  {
    icon: <Truck className="w-5 h-5 text-red-600" />,
    title: "Pengiriman Hari Sama",
    desc: "Armada kami siap antar semen, pasir, dan besi langsung ke proyek Anda di Surabaya.",
  },
  {
    icon: <Store className="w-5 h-5 text-red-600" />,
    title: "Toko Fisik Jelas",
    desc: "Bisa langsung datang ke toko di Klampis Harapan, Sukolilo. Bayar via QRIS, Transfer, atau Tunai.",
  },
  {
    icon: <MessageSquare className="w-5 h-5 text-red-600" />,
    title: "Respon Cepat",
    desc: "Admin ramah dan cepat merespon kebutuhan estimasi bahan via WhatsApp.",
  },
];

export default function TrustSection() {
  return (
    <section id="about" className="bg-white py-16 sm:py-20 border-y border-gray-100 scroll-mt-14">
      <div className="max-w-7xl mx-auto px-6">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-12 items-center">
          
          {/* Left Column: About Us & Trust Highlights */}
          <div className="lg:col-span-7">
            <motion.div
              initial={{ opacity: 0, y: 15 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              className="inline-flex items-center gap-2 px-3.5 py-1 rounded-full text-xs font-bold text-red-700 bg-red-50 border border-red-100 mb-4"
            >
              <Sparkles className="w-3.5 h-3.5 text-red-600" />
              Tentang Klampis Depo
            </motion.div>

            <motion.h2
              initial={{ opacity: 0, y: 15 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: 0.1 }}
              className="text-2xl sm:text-3xl lg:text-4xl font-extrabold text-gray-900 tracking-tight leading-snug mb-4"
            >
              Belanja Material Bangunan Lebih Mudah &{" "}
              <span className="text-red-600">Pelayanan Transparan.</span>
            </motion.h2>

            <motion.p
              initial={{ opacity: 0, y: 15 }}
              whileInView={{ opacity: 1, y: 0 }}
              viewport={{ once: true }}
              transition={{ delay: 0.15 }}
              className="text-gray-600 text-sm sm:text-base leading-relaxed mb-8"
            >
              UD. Klampis Depo melayani kebutuhan semen, cat tembok, pasir, dan besi beton untuk kontraktor maupun perorangan di Surabaya. Di kasir kami, setiap pembelian tercatat rapi secara digital dengan nota otomatis dan pembayaran instan QRIS / Tunai.
            </motion.p>

            {/* 4 Points in a 2x2 Grid */}
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              {trustPoints.map((point, index) => (
                <motion.div
                  key={index}
                  initial={{ opacity: 0, y: 10 }}
                  whileInView={{ opacity: 1, y: 0 }}
                  viewport={{ once: true }}
                  transition={{ delay: 0.2 + index * 0.05 }}
                  className="flex items-start gap-3 p-3.5 rounded-xl bg-gray-50/70 border border-gray-100 hover:border-red-200 hover:bg-red-50/20 transition-all"
                >
                  <div className="shrink-0 p-2 bg-white border border-gray-200 rounded-lg shadow-2xs">
                    {point.icon}
                  </div>
                  <div>
                    <h3 className="text-gray-900 font-bold text-sm mb-1">
                      {point.title}
                    </h3>
                    <p className="text-gray-500 text-xs leading-relaxed">
                      {point.desc}
                    </p>
                  </div>
                </motion.div>
              ))}
            </div>
          </div>

          {/* Right Column: Mini Interactive 3D Cashier & Customer */}
          <motion.div
            initial={{ opacity: 0, scale: 0.96 }}
            whileInView={{ opacity: 1, scale: 1 }}
            viewport={{ once: true }}
            transition={{ delay: 0.2 }}
            className="lg:col-span-5 flex flex-col items-center"
          >
            <div className="w-full max-w-[480px]">
              <CashierMini3D />
              <p className="text-center text-xs text-gray-600 mt-2.5 flex items-center justify-center gap-1.5 font-medium">
                <span>Pelayanan kasir langsung di toko fisik Jl. Klampis Harapan</span>
              </p>
            </div>
          </motion.div>

        </div>
      </div>
    </section>
  );
}
