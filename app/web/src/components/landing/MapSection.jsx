import bgImage from "../../assets/asset2.png";
import { motion } from "framer-motion";
import { MapPin, Navigation, Clock, Phone } from "lucide-react";

export default function MapSection() {
  const fadeUp = {
    hidden: { opacity: 0, y: 18 },
    visible: { opacity: 1, y: 0, transition: { duration: 0.45 } },
  };

  const serviceAreas = [
    "Sukolilo",
    "Klampis Ngasem",
    "Mulyorejo",
    "Rungkut",
    "Gubeng",
    "Tenggilis Mejoyo",
    "Kenjeran",
    "Surabaya Timur & Sekitarnya",
  ];

  return (
    <section
      id="lokasi"
      className="relative py-20 scroll-mt-14"
      style={{
        backgroundImage: `url(${bgImage})`,
        backgroundSize: "cover",
        backgroundPosition: "center",
      }}
    >
      <div className="absolute inset-0 bg-white/95"></div>
      <div className="relative max-w-6xl mx-auto px-6">
        <div className="text-center mb-10">
          <motion.div
            initial={{ opacity: 0, y: 10 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true }}
            className="inline-flex items-center gap-2 px-3.5 py-1 rounded-full text-xs font-bold text-red-700 bg-red-50 border border-red-100 mb-3"
          >
            <MapPin className="w-3.5 h-3.5 text-red-600" />
            Lokasi Toko Fisik Surabaya
          </motion.div>

          <motion.h2
            className="text-3xl sm:text-4xl font-extrabold text-gray-900 tracking-tight mb-4"
            initial="hidden"
            whileInView="visible"
            viewport={{ once: true, amount: 0.2 }}
            variants={fadeUp}
          >
            Kunjungi <span className="text-red-600">UD. Klampis Depo</span>
          </motion.h2>

          <motion.p
            className="text-gray-600 text-base max-w-2xl mx-auto"
            initial="hidden"
            whileInView="visible"
            viewport={{ once: true, amount: 0.2 }}
            variants={fadeUp}
          >
            Lebih puas melihat contoh material langsung. Datang ke toko kami di Jl. Klampis Harapan No. G-168, Sukolilo, Surabaya. Buka setiap hari melayani eceran & partai besar.
          </motion.p>
        </div>

        {/* Quick Info Bar */}
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 mb-8 max-w-4xl mx-auto">
          <div className="flex items-center gap-3 p-3.5 rounded-xl bg-white border border-gray-200 shadow-2xs">
            <MapPin className="w-5 h-5 text-red-600 shrink-0" />
            <div className="text-left text-xs">
              <span className="font-bold text-gray-900 block">Alamat Toko:</span>
              <span className="text-gray-600">Jl. Klampis Harapan G-168, Sukolilo</span>
            </div>
          </div>

          <div className="flex items-center gap-3 p-3.5 rounded-xl bg-white border border-gray-200 shadow-2xs">
            <Clock className="w-5 h-5 text-red-600 shrink-0" />
            <div className="text-left text-xs">
              <span className="font-bold text-gray-900 block">Jam Operasional:</span>
              <span className="text-gray-600">Senin - Minggu (08:00 - 17:00 WIB)</span>
            </div>
          </div>

          <div className="flex items-center gap-3 p-3.5 rounded-xl bg-white border border-gray-200 shadow-2xs">
            <Phone className="w-5 h-5 text-red-600 shrink-0" />
            <div className="text-left text-xs">
              <span className="font-bold text-gray-900 block">WhatsApp & Telepon:</span>
              <a href="https://wa.me/6285100549376" target="_blank" rel="noopener noreferrer" className="text-red-600 hover:underline font-semibold">
                0851-0054-9376
              </a>
            </div>
          </div>
        </div>

        {/* Google Maps Embed */}
        <motion.div
          className="rounded-2xl overflow-hidden shadow-lg border border-gray-200 max-w-5xl mx-auto mb-8 bg-white"
          initial={{ opacity: 0, scale: 0.98 }}
          whileInView={{ opacity: 1, scale: 1 }}
          viewport={{ once: true, amount: 0.2 }}
          transition={{ duration: 0.4 }}
        >
          <iframe
            src="https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3958.125332253869!2d112.7793589!3d-7.2952918!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x2dd7fa5b4b0bfce1%3A0xa07b8b8602f4a3db!2sUD.%20Klampis%20Depo!5e0!3m2!1sen!2sid!4v1692960721066!5m2!1sen!2sid"
            width="100%"
            height="420"
            style={{ border: 0 }}
            allowFullScreen=""
            loading="lazy"
            referrerPolicy="no-referrer-when-downgrade"
            title="Lokasi Google Maps UD. Klampis Depo Surabaya"
          ></iframe>
        </motion.div>

        {/* Local Area Coverage Badges for SEO Signals */}
        <div className="text-center max-w-4xl mx-auto">
          <p className="text-xs font-bold text-gray-700 uppercase tracking-wider mb-3">
            Armada Kirim Hari Sama Melayani Wilayah:
          </p>
          <div className="flex flex-wrap justify-center gap-2">
            {serviceAreas.map((area, idx) => (
              <span
                key={idx}
                className="px-3 py-1 bg-white border border-gray-200 rounded-full text-xs font-medium text-gray-700 shadow-2xs hover:border-red-300 transition-colors"
              >
                📍 {area}
              </span>
            ))}
          </div>

          <div className="mt-6 flex justify-center gap-4">
            <a
              href="https://maps.google.com/?cid=11563968270146053083"
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex items-center gap-2 px-5 py-2.5 rounded-xl bg-slate-900 hover:bg-slate-800 text-white text-xs font-bold shadow-sm transition-all"
            >
              <Navigation className="w-4 h-4 text-yellow-400" />
              Buka di Google Maps
            </a>
          </div>
        </div>
      </div>
    </section>
  );
}
