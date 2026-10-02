import React from 'react';
import { Crown, Lock, X } from 'lucide-react';

export default function UpgradeModal({ isOpen, onClose, feature, currentTier }) {
  if (!isOpen) return null;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/50 backdrop-blur-sm">
      <div className="bg-white rounded-xl shadow-xl w-full max-w-md overflow-hidden relative animate-in fade-in zoom-in duration-200">
        <button
          onClick={onClose}
          className="absolute top-4 right-4 text-gray-400 hover:text-gray-600 transition-colors"
        >
          <X className="w-5 h-5" />
        </button>

        <div className="p-6">
          <div className="w-12 h-12 bg-red-100 rounded-full flex items-center justify-center mb-4 text-red-600 mx-auto">
            <Lock className="w-6 h-6" />
          </div>
          
          <h2 className="text-xl font-bold text-center text-gray-900 mb-2">
            Upgrade ke Tokoku Rameh Pro
          </h2>
          
          <p className="text-gray-500 text-center mb-6 text-sm">
            {feature ? `Fitur ${feature} hanya tersedia untuk plan Pro & Max.` : 'Anda telah mencapai batas penggunaan pada plan saat ini.'}
          </p>

          <div className="bg-gray-50 rounded-lg p-4 mb-6 border border-gray-100">
            <h3 className="font-semibold text-gray-900 mb-3 flex items-center gap-2 text-sm">
              <Crown className="w-4 h-4 text-yellow-500" />
              Keuntungan Pro:
            </h3>
            <ul className="space-y-2 text-sm text-gray-600">
              <li className="flex items-start gap-2">
                <span className="text-red-500 mt-0.5">•</span>
                Kapasitas item & user lebih besar
              </li>
              <li className="flex items-start gap-2">
                <span className="text-red-500 mt-0.5">•</span>
                Kustomisasi teks footer pada struk
              </li>
              <li className="flex items-start gap-2">
                <span className="text-red-500 mt-0.5">•</span>
                Akses fitur laporan & analitik lengkap
              </li>
              <li className="flex items-start gap-2">
                <span className="text-red-500 mt-0.5">•</span>
                Prioritas dukungan (Support)
              </li>
            </ul>
          </div>

          <div className="flex gap-3">
            <button
              onClick={onClose}
              className="flex-1 px-4 py-2 text-sm font-medium text-gray-700 bg-white border border-gray-300 rounded-lg hover:bg-gray-50 transition-colors"
            >
              Tutup
            </button>
            <a
              href="https://wa.me/6285100549376?text=Halo,%20saya%20tertarik%20upgrade%20ke%20Tokoku%20Rameh%20Pro"
              target="_blank"
              rel="noopener noreferrer"
              className="flex-1 px-4 py-2 text-sm font-medium text-white bg-red-600 rounded-lg hover:bg-red-700 transition-colors text-center"
            >
              Hubungi Admin
            </a>
          </div>
        </div>
      </div>
    </div>
  );
}
