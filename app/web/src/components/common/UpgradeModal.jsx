import React from "react";
import { Crown, Lock, X } from "lucide-react";

export default function UpgradeModal({ isOpen, onClose, feature, currentTier }) {
  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/50 p-4 backdrop-blur-sm">
      <div className="relative w-full max-w-md overflow-hidden rounded-2xl border border-[#e8ecf2] bg-white shadow-2xl">
        <button
          onClick={onClose}
          className="absolute right-4 top-4 text-slate-400 transition-colors hover:text-slate-600"
        >
          <X className="w-5 h-5" />
        </button>

        <div className="p-6">
          <div className="mx-auto mb-4 flex size-12 items-center justify-center rounded-2xl bg-red-50 text-red-600 ring-1 ring-red-100">
            <Lock className="w-6 h-6" />
          </div>

          <h2 className="mb-2 text-center text-xl font-bold tracking-tight text-slate-900">
            Upgrade ke Tokoku Rameh Pro
          </h2>

          <p className="mb-6 text-center text-sm text-slate-500">
            {feature
              ? `Fitur ${feature} hanya tersedia untuk plan Pro & Max.`
              : "Anda telah mencapai batas penggunaan pada plan saat ini."}
          </p>

          <div className="mb-6 rounded-xl border border-[#eef1f6] bg-slate-50 p-4">
            <h3 className="mb-3 flex items-center gap-2 text-sm font-semibold text-slate-900">
              <Crown className="h-4 w-4 text-yellow-500" />
              Keuntungan Pro:
            </h3>
            <ul className="space-y-2 text-sm text-slate-600">
              <li className="flex items-start gap-2">
                <span className="mt-0.5 text-red-500">•</span>
                Kapasitas item & user lebih besar
              </li>
              <li className="flex items-start gap-2">
                <span className="mt-0.5 text-red-500">•</span>
                Kustomisasi teks footer pada struk
              </li>
              <li className="flex items-start gap-2">
                <span className="mt-0.5 text-red-500">•</span>
                Akses fitur laporan & analitik lengkap
              </li>
              <li className="flex items-start gap-2">
                <span className="mt-0.5 text-red-500">•</span>
                Prioritas dukungan (Support)
              </li>
            </ul>
          </div>

          <div className="flex gap-3">
            <button
              onClick={onClose}
              className="flex-1 rounded-xl border border-[#dfe4ec] bg-white px-4 py-2 text-sm font-medium text-slate-700 transition-colors hover:bg-slate-50"
            >
              Tutup
            </button>
            <a
              href="https://wa.me/6285100549376?text=Halo,%20saya%20tertarik%20upgrade%20ke%20Tokoku%20Rameh%20Pro"
              target="_blank"
              rel="noopener noreferrer"
              className="flex-1 rounded-xl bg-red-600 px-4 py-2 text-center text-sm font-semibold text-white transition-colors hover:bg-red-700"
            >
              Hubungi Admin
            </a>
          </div>
        </div>
      </div>
    </div>
  );
}
