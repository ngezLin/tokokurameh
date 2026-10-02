import React, { useState, useEffect } from 'react';
import { getSubscriptionStatus } from '../services/storeService';
import toast from 'react-hot-toast';
import { Crown, Check, AlertCircle, Calendar } from 'lucide-react';

export default function Subscription() {
  const [loading, setLoading] = useState(true);
  const [data, setData] = useState(null);

  useEffect(() => {
    fetchStatus();
  }, []);

  const fetchStatus = async () => {
    try {
      setLoading(true);
      const res = await getSubscriptionStatus();
      setData(res);
    } catch (error) {
      toast.error('Gagal mengambil data langganan');
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return (
      <div className="p-6 flex justify-center items-center h-64">
        <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-red-600"></div>
      </div>
    );
  }

  if (!data) return null;

  // Map flat API response to component-friendly shape
  const store = {
    tier: data.tier || 'free',
    subscription_end: data.subscription_expires_at,
    subscription_status: data.subscription_status,
  };
  const usage = { items: data.current_item_count || 0, users: data.current_user_count || 0 };
  const limits = { max_items: data.max_items || 100, max_users: data.max_users || 2 };
  const isProOrMax = store.tier === 'pro' || store.tier === 'max';

  const itemsPercent = Math.min(100, (usage.items / limits.max_items) * 100);
  const usersPercent = Math.min(100, (usage.users / limits.max_users) * 100);

  const getTierColor = (tier) => {
    switch (tier) {
      case 'pro': return 'bg-blue-100 text-blue-700 border-blue-200';
      case 'max': return 'bg-purple-100 text-purple-700 border-purple-200';
      default: return 'bg-gray-100 text-gray-700 border-gray-200';
    }
  };

  return (
    <div className="p-6 max-w-5xl mx-auto space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-gray-900">Subscription</h1>
          <p className="text-gray-500 text-sm mt-1">Kelola paket langganan dan limit toko Anda</p>
        </div>
        <span className={`px-4 py-1.5 rounded-full text-sm font-semibold border uppercase tracking-wide flex items-center gap-2 ${getTierColor(store.tier)}`}>
          {isProOrMax && <Crown className="w-4 h-4" />}
          {store.tier || 'Free'} Plan
        </span>
      </div>

      {isProOrMax && store.subscription_end && (
        <div className="bg-white p-5 rounded-xl border border-gray-200 shadow-sm flex items-center gap-4">
          <div className="w-10 h-10 rounded-full bg-green-100 flex items-center justify-center text-green-600 shrink-0">
            <Calendar className="w-5 h-5" />
          </div>
          <div>
            <h3 className="font-semibold text-gray-900">Masa Aktif Langganan</h3>
            <p className="text-sm text-gray-600 mt-0.5">
              Berlaku hingga {new Date(store.subscription_end).toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' })}
            </p>
          </div>
        </div>
      )}

      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <div className="bg-white p-6 rounded-xl border border-gray-200 shadow-sm">
          <h3 className="font-semibold text-gray-900 mb-4 flex items-center gap-2">
            <span className="w-2 h-2 rounded-full bg-red-500"></span>
            Penggunaan Item
          </h3>
          <div className="space-y-2">
            <div className="flex justify-between text-sm">
              <span className="text-gray-600">{usage.items} dari {limits.max_items} item</span>
              <span className="font-medium text-gray-900">{Math.round(itemsPercent)}%</span>
            </div>
            <div className="h-2.5 bg-gray-100 rounded-full overflow-hidden">
              <div 
                className={`h-full rounded-full transition-all ${itemsPercent > 90 ? 'bg-red-500' : 'bg-green-500'}`}
                style={{ width: `${itemsPercent}%` }}
              ></div>
            </div>
            {itemsPercent > 90 && (
              <p className="text-xs text-red-500 mt-2 flex items-center gap-1">
                <AlertCircle className="w-3 h-3" /> Hampir mencapai batas limit item
              </p>
            )}
          </div>
        </div>

        <div className="bg-white p-6 rounded-xl border border-gray-200 shadow-sm">
          <h3 className="font-semibold text-gray-900 mb-4 flex items-center gap-2">
            <span className="w-2 h-2 rounded-full bg-blue-500"></span>
            Penggunaan Kasir (User)
          </h3>
          <div className="space-y-2">
            <div className="flex justify-between text-sm">
              <span className="text-gray-600">{usage.users} dari {limits.max_users} user</span>
              <span className="font-medium text-gray-900">{Math.round(usersPercent)}%</span>
            </div>
            <div className="h-2.5 bg-gray-100 rounded-full overflow-hidden">
              <div 
                className={`h-full rounded-full transition-all ${usersPercent > 90 ? 'bg-red-500' : 'bg-blue-500'}`}
                style={{ width: `${usersPercent}%` }}
              ></div>
            </div>
            {usersPercent > 90 && (
              <p className="text-xs text-red-500 mt-2 flex items-center gap-1">
                <AlertCircle className="w-3 h-3" /> Hampir mencapai batas limit user
              </p>
            )}
          </div>
        </div>
      </div>

      <h2 className="text-xl font-bold text-gray-900 pt-4">Pilihan Paket</h2>
      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <PlanCard 
          name="Free" 
          price="Rp 0" 
          period="selamanya"
          features={['Maksimal 100 Item', 'Maksimal 2 Kasir', 'Struk standar dengan watermark', 'Riwayat transaksi 14 hari']}
          currentTier={store.tier}
          targetTier="free"
        />
        <div className="space-y-4">
          <PlanCard 
            name="Pro" 
            price="Rp 200.000" 
            period="per bulan"
            altPrice="Rp 1.800.000 / per tahun (hemat Rp 600rb)"
            features={['Maksimal 10.000 Item', 'Maksimal 5 Kasir', 'Custom footer di struk', 'Riwayat transaksi tanpa batas', 'Laporan & Ekspor CSV', 'Purchase Order & Absensi']}
            currentTier={store.tier}
            targetTier="pro"
            highlight
          />
        </div>
      </div>

      <div className="bg-red-50 border border-red-100 p-6 rounded-xl text-center space-y-4">
        <h3 className="font-semibold text-red-900 text-lg">Tertarik untuk Upgrade?</h3>
        <p className="text-red-700 text-sm max-w-md mx-auto">
          Pembayaran dilakukan via transfer bank. Hubungi admin melalui WhatsApp untuk aktivasi paket Pro.
        </p>
        <div className="bg-white inline-block p-4 rounded-lg border border-red-200 text-left">
          <p className="text-xs text-gray-500 uppercase tracking-wider font-semibold mb-1">Rekening Pembayaran</p>
          <p className="font-bold text-gray-900">BCA 1234567890</p>
          <p className="text-sm text-gray-600">a.n. Tokoku Rameh</p>
        </div>
        <div>
          <a
            href="https://wa.me/6285100549376?text=Halo,%20saya%20ingin%20upgrade%20langganan%20Toko%20saya%20ke%20Pro"
            target="_blank"
            rel="noopener noreferrer"
            className="inline-block bg-red-600 text-white px-6 py-2.5 rounded-lg font-medium hover:bg-red-700 transition-colors shadow-sm"
          >
            Hubungi Admin via WhatsApp
          </a>
        </div>
      </div>
    </div>
  );
}

function PlanCard({ name, price, period, altPrice, features, currentTier, targetTier, highlight }) {
  const isCurrent = (currentTier || 'free') === targetTier;

  return (
    <div className={`bg-white rounded-xl border p-6 flex flex-col ${highlight ? 'border-red-300 shadow-md relative' : 'border-gray-200'}`}>
      {highlight && (
        <span className="absolute -top-3 left-1/2 -translate-x-1/2 bg-red-500 text-white text-[10px] font-bold uppercase tracking-wider py-1 px-3 rounded-full">
          Rekomendasi
        </span>
      )}
      <div className="mb-4">
        <h3 className="text-lg font-bold text-gray-900">{name}</h3>
        <div className="mt-2 flex items-baseline gap-1">
          <span className="text-2xl font-extrabold text-gray-900">{price}</span>
          <span className="text-sm text-gray-500">/{period}</span>
        </div>
        {altPrice && (
          <p className="text-xs text-green-600 font-medium mt-1.5">{altPrice}</p>
        )}
      </div>
      <ul className="space-y-3 mb-8 flex-1">
        {features.map((f, i) => (
          <li key={i} className="flex items-start gap-2 text-sm text-gray-600">
            <Check className="w-4 h-4 text-green-500 shrink-0 mt-0.5" />
            <span>{f}</span>
          </li>
        ))}
      </ul>
      <div className={`py-2 text-center rounded-lg text-sm font-semibold border ${isCurrent ? 'bg-gray-100 text-gray-500 border-gray-200' : highlight ? 'bg-red-50 text-red-600 border-red-200' : 'bg-gray-50 text-gray-600 border-gray-200'}`}>
        {isCurrent ? 'Paket Saat Ini' : 'Tersedia'}
      </div>
    </div>
  );
}
