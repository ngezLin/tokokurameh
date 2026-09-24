import { Paintbrush, Construction, Layers, Weight, Home, Droplets } from "lucide-react";
import { motion } from "framer-motion";

const products = [
  {
    icon: <Construction className="w-8 h-8 text-red-600" />,
    title: "Semen & Pasir",
    desc: "Sedia berbagai merk semen berkualitas dan pasir bersih untuk cor/pasang bata.",
  },
  {
    icon: <Paintbrush className="w-8 h-8 text-red-600" />,
    title: "Cat Tembok & Kayu",
    desc: "Pilihan warna lengkap untuk mempercantik rumah Anda, dalam maupun luar.",
  },
  {
    icon: <Weight className="w-8 h-8 text-red-600" />,
    title: "Besi Beton",
    desc: "Besi berbagai ukuran untuk pondasi bangunan yang kokoh dan tahan lama.",
  },
  {
    icon: <Layers className="w-8 h-8 text-red-600" />,
    title: "Genteng & Atap",
    desc: "Lindungi rumah dari hujan dan panas dengan pilihan atap yang awet.",
  },
  {
    icon: <Droplets className="w-8 h-8 text-red-600" />,
    title: "Pipa & Sanitari",
    desc: "Kebutuhan saluran air lengkap, mulai dari pipa PVC hingga kran air.",
  },
  {
    icon: <Home className="w-8 h-8 text-red-600" />,
    title: "Alat Pertukangan",
    desc: "Cangkul, palu, meteran, dan alat lainnya untuk memudahkan pekerjaan Anda.",
  },
];

export default function Features() {
  const card = {
    hidden: { opacity: 0, y: 16 },
    visible: { opacity: 1, y: 0, transition: { duration: 0.4 } },
  };

  return (
    <section id="what-we-sell" className="bg-white py-20 sm:py-28">
      <div className="max-w-7xl mx-auto px-6">
        <div className="text-center mb-14">
          <h2 className="text-3xl font-extrabold text-gray-900 tracking-tight mb-3">
            Katalog Material Bangunan Lengkap
          </h2>
          <p className="text-gray-500 text-base">
            Semua kebutuhan bangun rumah Anda ada di Klampis Depo Surabaya.
          </p>
        </div>
        
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
          {products.map((p, i) => (
            <motion.div
              key={i}
              variants={card}
              initial="hidden"
              whileInView="visible"
              viewport={{ once: true, amount: 0.2 }}
              whileHover={{ y: -4 }}
              className="bg-white border border-gray-200 rounded-xl p-6 shadow-sm hover:border-red-400 hover:shadow-md transition-all group"
            >
              <div className="mb-4">
                {p.icon}
              </div>
              <h3 className="font-bold text-lg mb-2 text-gray-900 group-hover:text-red-600 transition-colors">
                {p.title}
              </h3>
              <p className="text-gray-500 text-sm leading-relaxed">
                {p.desc}
              </p>
            </motion.div>
          ))}
        </div>
      </div>
    </section>
  );
}
