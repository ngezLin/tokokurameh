import { motion } from "framer-motion";
import { BASE_URL } from "../../services/api";

export default function ProductCard({ item }) {
  const placeholder =
    "https://lh5.googleusercontent.com/proxy/211Ca3xFzqt_aKp8B3LjO8T7etZyEKVXv2NN4wHJDIH0ZmcGBWKho21SCa19Bh6AmanXwC3MeP3mmaiWcGkFV_mDYZLhZ0UszlBVMLo7eGRvXXgnFAr9mvAJe6czDTPMKU-ja5rX0ItRgR2tpK077vt5yOV6ottZGMon2A=w160-h120-k-no";

  const renderDescription = (desc) => {
    if (!desc) return "Deskripsi tidak tersedia.";
    try {
      const parsed = JSON.parse(desc);
      if (parsed && typeof parsed === "object") {
        return Object.entries(parsed)
          .map(([key, val]) => `${key}: ${val}`)
          .join(" | ");
      }
    } catch (e) {
      // Return raw string if parsing fails
    }
    return desc;
  };

  return (
    <motion.div
      whileHover={{ y: -4 }}
      transition={{ duration: 0.2 }}
      className="group bg-white rounded-lg overflow-hidden border border-gray-200 hover:border-red-400 hover:shadow-md transition-all flex flex-col"
      role="article"
      aria-label={item?.name || "Produk"}
    >
      <div className="relative overflow-hidden bg-gray-50 aspect-square">
        <img
          src={
            item?.image_url
              ? String(item?.image_url).startsWith("http")
                ? item.image_url
                : `${BASE_URL}${item.image_url}`
              : placeholder
          }
          alt={item?.name || "Produk"}
          className="w-full h-full object-cover transition-transform duration-300 group-hover:scale-105"
        />
      </div>
      <div className="p-4 flex-1 flex flex-col justify-between">
        <div>
          <h3 className="font-semibold text-sm mb-1 text-gray-900 line-clamp-2 group-hover:text-red-600 transition-colors">
            {item?.name}
          </h3>
          <p className="text-gray-500 text-xs mb-3 line-clamp-1">
            {renderDescription(item?.description)}
          </p>
        </div>
        <p className="font-bold text-red-600 text-base tracking-tight">
          Rp {(item?.price ?? 0).toLocaleString("id-ID")}
        </p>
      </div>
    </motion.div>
  );
}
