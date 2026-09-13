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
          type="text"
          placeholder="Cari produk bangunan..."
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          className="w-full max-w-md px-4 py-2.5 bg-white border border-gray-300 rounded-lg text-gray-900 placeholder-gray-400 focus:outline-none focus:border-red-500 focus:ring-1 focus:ring-red-500 transition-all font-medium text-sm shadow-sm"
          aria-label="Cari produk"
        />
      </div>

      {filteredItems.length === 0 ? (
        <p className="text-center text-gray-500 py-16 italic text-base">
          Produk tidak tersedia saat ini.
        </p>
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
