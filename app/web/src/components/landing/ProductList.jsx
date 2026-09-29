import { useState } from "react";
import { motion } from "framer-motion";
import ProductCard from "./ProductCard";

export default function ProductList({ items }) {
  const [search, setSearch] = useState("");

  const filteredItems = items.filter((item) =>
    item.name.toLowerCase().includes(search.toLowerCase()),
  );

  const container = {
    hidden: { opacity: 0 },
    visible: {
      opacity: 1,
      transition: { staggerChildren: 0.08, delayChildren: 0.1 },
    },
  };
  const itemVar = {
    hidden: { opacity: 0, y: 18 },
    visible: { opacity: 1, y: 0, transition: { duration: 0.4 } },
  };

  return (
    <section className="max-w-7xl mx-auto px-6 py-16 sm:py-20">
      <h2 className="text-3xl font-extrabold mb-8 text-center text-gray-900 tracking-tight">
        Produk <span className="text-red-600">Pilihan</span>
      </h2>

      <div className="flex justify-center mb-8">
        <input
          type="search"
          placeholder="Cari semen, cat, besi, pasir..."
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          className="w-full max-w-md px-4 py-2.5 bg-white border border-gray-300 rounded-lg text-gray-900 placeholder-gray-400 focus:outline-none focus:border-red-500 focus:ring-2 focus:ring-red-500/20 transition-all font-medium text-sm shadow-sm"
          aria-label="Cari produk bangunan"
        />
      </div>

      {filteredItems.length === 0 ? (
        <div className="text-center py-12 px-4 bg-gray-50 rounded-xl border border-gray-100 max-w-md mx-auto">
          <p className="text-gray-700 font-semibold text-base mb-1">
            Produk tidak ditemukan
          </p>
          <p className="text-gray-500 text-xs leading-relaxed">
            Tidak ada barang yang cocok dengan kata kunci &quot;{search}&quot;. Coba cari produk lain atau hubungi kami lewat WhatsApp.
          </p>
        </div>
      ) : (
        <motion.div
          variants={container}
          initial="hidden"
          whileInView="visible"
          viewport={{ once: true, amount: 0.15 }}
          className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 gap-4"
        >
          {filteredItems.map((item) => (
            <motion.div key={item.id} variants={itemVar}>
              <ProductCard item={item} />
            </motion.div>
          ))}
        </motion.div>
      )}
    </section>
  );
}
