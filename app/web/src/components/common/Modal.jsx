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
            className="absolute inset-0 bg-slate-900/40 backdrop-blur-[2px]"
            onClick={onClose}
          />

          {/* Content */}
          <motion.div
            initial={{ opacity: 0, scale: 0.97, y: 10 }}
            animate={{ opacity: 1, scale: 1, y: 0 }}
            exit={{ opacity: 0, scale: 0.97, y: 10 }}
            transition={{ duration: 0.18, ease: "easeOut" }}
            className={`relative ${maxWidth} w-full overflow-hidden rounded-2xl border border-[#e8ecf2] bg-white shadow-2xl max-h-[90vh] overflow-y-auto`}
          >
            {/* Header */}
            {(title || onClose) && (
              <div className="sticky top-0 z-10 flex items-center justify-between border-b border-[#eef1f6] bg-white/95 px-5 py-4 backdrop-blur">
                {title && (
                  <h2 className="text-base font-bold tracking-tight text-slate-900">
                    {title}
                  </h2>
                )}
                {onClose && (
                  <button
                    onClick={onClose}
                    aria-label="Tutup modal"
                    className="rounded-lg p-1.5 text-slate-400 transition-colors hover:bg-slate-100 hover:text-slate-700 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-red-500"
                  >
                    <X className="w-5 h-5" />
                  </button>
                )}
              </div>
            )}

            {/* Body */}
            <div className="p-5 text-slate-800">{children}</div>
          </motion.div>
        </div>
      )}
    </AnimatePresence>
  );
}
