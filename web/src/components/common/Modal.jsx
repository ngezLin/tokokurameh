import { motion, AnimatePresence } from "framer-motion";
import { X } from "lucide-react";

export default function Modal({
  isOpen,
  onClose,
  children,
  title,
  maxWidth = "max-w-lg",
}) {
  return (
    <AnimatePresence>
      {isOpen && (
        <div className="fixed inset-0 z-50 flex items-center justify-center p-4">
          {/* Overlay */}
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            transition={{ duration: 0.15 }}
            className="absolute inset-0 bg-black/40"
            onClick={onClose}
          />

          {/* Content */}
          <motion.div
            initial={{ opacity: 0, scale: 0.98, y: 8 }}
            animate={{ opacity: 1, scale: 1, y: 0 }}
            exit={{ opacity: 0, scale: 0.98, y: 8 }}
            transition={{ duration: 0.15, ease: "easeOut" }}
            className={`relative ${maxWidth} w-full bg-white border border-gray-200 rounded-xl shadow-xl max-h-[90vh] overflow-y-auto`}
          >
            {/* Header */}
            {(title || onClose) && (
              <div className="flex items-center justify-between px-5 py-4 border-b border-gray-100 bg-white">
                {title && (
                  <h2 className="text-base font-bold text-gray-900">{title}</h2>
                )}
                {onClose && (
                  <button
                    onClick={onClose}
                    aria-label="Tutup modal"
                    className="p-1.5 rounded-lg text-gray-400 hover:text-gray-700 hover:bg-gray-100 transition-colors focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-red-500"
                  >
                    <X className="w-5 h-5" />
                  </button>
                )}
              </div>
            )}

            {/* Body */}
            <div className="p-5 text-gray-800">{children}</div>
          </motion.div>
        </div>
      )}
    </AnimatePresence>
  );
}
