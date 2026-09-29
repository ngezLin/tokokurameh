import { motion } from "framer-motion";
import { MessageCircle, ShoppingBag } from "lucide-react";

export default function CTASection() {
  return (
    <section className="bg-red-600 py-16 overflow-hidden relative">
      <div className="max-w-4xl mx-auto px-6 relative z-10 text-center text-white">
        <motion.h2 
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          className="text-3xl md:text-4xl font-extrabold mb-4 tracking-tight"
        >
          Butuh Bahan Bangunan di Surabaya?
        </motion.h2>
        <motion.p 
          initial={{ opacity: 0, y: 20 }}
          whileInView={{ opacity: 1, y: 0 }}
          transition={{ delay: 0.1 }}
          className="text-lg text-red-100 mb-8 max-w-2xl mx-auto leading-relaxed"
        >
          Langsung chat admin kami atau mampir ke Tokopedia kami. Stok selalu ready, harga bersaing!
        </motion.p>

        <div className="flex flex-col sm:flex-row items-center justify-center gap-4">
          <motion.a
            href="https://wa.me/6285100549376"
            target="_blank"
            rel="noopener noreferrer"
            whileHover={{ scale: 1.02 }}
            whileTap={{ scale: 0.98 }}
            className="flex items-center gap-2.5 bg-white text-red-600 hover:bg-gray-50 px-7 py-3 rounded-lg font-bold text-base shadow-sm transition-all w-full sm:w-auto justify-center min-h-[44px] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white focus-visible:ring-offset-2 focus-visible:ring-offset-red-600"
          >
            <MessageCircle className="w-5 h-5" />
            Chat via WhatsApp
          </motion.a>
          
          <motion.a
            href="https://www.tokopedia.com/klampisdepo"
            target="_blank"
            rel="noopener noreferrer"
            whileHover={{ scale: 1.02 }}
            whileTap={{ scale: 0.98 }}
            className="flex items-center gap-2.5 bg-red-700 border border-red-500 text-white px-7 py-3 rounded-lg font-bold text-base hover:bg-red-800 transition-all w-full sm:w-auto justify-center min-h-[44px] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-white focus-visible:ring-offset-2 focus-visible:ring-offset-red-600"
          >
            <ShoppingBag className="w-5 h-5" />
            Beli di Tokopedia
          </motion.a>
        </div>
      </div>
    </section>
  );
}
