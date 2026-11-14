import React, { useState, useEffect } from 'react';
import { getSubscriptionStatus } from '../services/storeService';
import toast from 'react-hot-toast';
import { Crown, Check, AlertCircle, Calendar, Sparkles } from 'lucide-react';

const subscriptionWhatsApp = '6285336047865';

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
      <div className="flex h-64 items-center justify-center p-6">
        <div className="h-8 w-8 animate-spin rounded-full border-[3px] border-red-600 border-t-transparent"></div>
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
      case 'pro': return 'bg-blue-50 text-blue-700 border-blue-200';
      case 'max': return 'bg-purple-50 text-purple-700 border-purple-200';
      default: return 'bg-slate-100 text-slate-700 border-slate-200';
    }
  };

  return (
    <div className="mx-auto max-w-5xl space-y-6 p-4 sm:p-6 lg:p-8">
      <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
        <div>
          <div className="mb-1 flex items-center gap-3">
            <div className="flex size-11 items-center justify-center rounded-xl bg-red-50 text-red-600 ring-1 ring-red-100">
              <Crown className="h-5 w-5" />
            </div>
            <h1 className="text-2xl font-extrabold tracking-tight text-slate-900">Subscription</h1>
          </div>
          <p className="text-sm text-slate-500">Kelola paket langganan dan limit toko Anda</p>
        </div>
        <span className={`inline-flex items-center gap-2 self-start rounded-full border px-4 py-1.5 text-sm font-bold uppercase tracking-wide sm:self-auto ${getTierColor(store.tier)}`}>
          {isProOrMax && <Crown className="h-4 w-4" />}
          {store.tier || 'Free'} Plan
        </span>
      </div>

      {isProOrMax && store.subscription_end && (
        <div className="flex items-center gap-4 rounded-2xl border border-[#e8ecf2] bg-white p-5 shadow-[0_1px_2px_rgba(15,23,42,0.04),0_16px_34px_-24px_rgba(15,23,42,0.18)]">
          <div className="flex size-11 shrink-0 items-center justify-center rounded-xl bg-emerald-50 text-emerald-600 ring-1 ring-emerald-100">
            <Calendar className="h-5 w-5" />
          </div>
          <div>
            <h3 className="font-bold text-slate-900">Masa Aktif Langganan</h3>
            <p className="mt-0.5 text-sm text-slate-600">
              Berlaku hingga {new Date(store.subscription_end).toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' })}
            </p>
          </div>
        </div>
      )}

      <div className="grid grid-cols-1 gap-6 md:grid-cols-2">
        <div className="rounded-2xl border border-[#e8ecf2] bg-white p-6 shadow-[0_1px_2px_rgba(15,23,42,0.04),0_16px_34px_-24px_rgba(15,23,42,0.18)]">
          <h3 className="mb-4 flex items-center gap-2 font-bold text-slate-900">
            <span className="h-2 w-2 rounded-full bg-red-500"></span>
            Penggunaan Item
          </h3>
          <div className="space-y-2">
            <div className="flex justify-between text-sm">
              <span className="text-slate-600">{usage.items} dari {limits.max_items} item</span>
              <span className="font-bold text-slate-900 tabular-nums">{Math.round(itemsPercent)}%</span>
            </div>
            <div className="h-2.5 overflow-hidden rounded-full bg-slate-100">
              <div
                className={`h-full rounded-full transition-all ${itemsPercent > 90 ? 'bg-red-500' : 'bg-emerald-500'}`}
                style={{ width: `${itemsPercent}%` }}
              ></div>
            </div>
            {itemsPercent > 90 && (
              <p className="mt-2 flex items-center gap-1 text-xs font-medium text-red-600">
                <AlertCircle className="h-3 w-3" /> Hampir mencapai batas limit item
              </p>
            )}
          </div>
        </div>

        <div className="rounded-2xl border border-[#e8ecf2] bg-white p-6 shadow-[0_1px_2px_rgba(15,23,42,0.04),0_16px_34px_-24px_rgba(15,23,42,0.18)]">
          <h3 className="mb-4 flex items-center gap-2 font-bold text-slate-900">
            <span className="h-2 w-2 rounded-full bg-blue-500"></span>
            Penggunaan Kasir (User)
          </h3>
          <div className="space-y-2">
            <div className="flex justify-between text-sm">
              <span className="text-slate-600">{usage.users} dari {limits.max_users} user</span>
              <span className="font-bold text-slate-900 tabular-nums">{Math.round(usersPercent)}%</span>
            </div>
            <div className="h-2.5 overflow-hidden rounded-full bg-slate-100">
              <div
                className={`h-full rounded-full transition-all ${usersPercent > 90 ? 'bg-red-500' : 'bg-blue-500'}`}
                style={{ width: `${usersPercent}%` }}
              ></div>
            </div>
            {usersPercent > 90 && (
              <p className="mt-2 flex items-center gap-1 text-xs font-medium text-red-600">
                <AlertCircle className="h-3 w-3" /> Hampir mencapai batas limit user
              </p>
            )}
          </div>
        </div>
      </div>

      <h2 className="pt-2 text-xl font-extrabold tracking-tight text-slate-900">Pilihan Paket</h2>
      <div className="grid grid-cols-1 gap-6 md:grid-cols-2">
        <PlanCard
          name="Free"
          features={['Maksimal 100 Item', 'Maksimal 2 Kasir', 'Struk standar dengan watermark', 'Riwayat transaksi 14 hari']}
          currentTier={store.tier}
          targetTier="free"
        />
        <div className="space-y-4">
          <PlanCard
            name="Pro"
            features={['Maksimal 10.000 Item', 'Maksimal 5 Kasir', 'Custom footer di struk', 'Riwayat transaksi tanpa batas', 'Laporan & Ekspor CSV', 'Purchase Order & Absensi']}
            currentTier={store.tier}
            targetTier="pro"
            highlight
          />
        </div>
      </div>

      <div className="space-y-4 rounded-2xl border border-red-100 bg-red-50 p-6 text-center">
        <div className="mx-auto flex size-11 items-center justify-center rounded-xl bg-red-600 text-white shadow-md shadow-red-600/25">
          <Sparkles className="h-5 w-5" />
        </div>
        <h3 className="text-lg font-bold text-red-900">Tertarik untuk Upgrade?</h3>
        <p className="mx-auto max-w-md text-sm text-red-700">
          Hubungi kami melalui WhatsApp untuk informasi langganan.
        </p>
        <div>
          <a
            href={`https://wa.me/${subscriptionWhatsApp}?text=Halo,%20saya%20ingin%20bertanya%20tentang%20langganan%20Tokoku%20Rameh`}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-block rounded-xl bg-red-600 px-6 py-2.5 font-semibold text-white shadow-sm shadow-red-600/25 transition-colors hover:bg-red-700"
          >
            WhatsApp 0853-3604-7865
          </a>
        </div>
      </div>
    </div>
  );
}

function PlanCard({ name, features, currentTier, targetTier, highlight }) {
  const isCurrent = (currentTier || 'free') === targetTier;

  return (
    <div className={`relative flex flex-col rounded-2xl border bg-white p-6 ${highlight ? 'border-red-300 shadow-[0_1px_2px_rgba(15,23,42,0.04),0_24px_44px_-26px_rgba(230,0,18,0.35)]' : 'border-[#e8ecf2] shadow-[0_1px_2px_rgba(15,23,42,0.04),0_16px_34px_-24px_rgba(15,23,42,0.18)]'}`}>
      {highlight && (
        <span className="absolute -top-3 left-1/2 -translate-x-1/2 rounded-full bg-red-600 px-3 py-1 text-[10px] font-bold uppercase tracking-wider text-white shadow-sm">
          Rekomendasi
        </span>
      )}
      <div className="mb-4">
        <h3 className="text-lg font-bold text-slate-900">{name}</h3>
      </div>
      <ul className="mb-8 flex-1 space-y-3">
        {features.map((f, i) => (
          <li key={i} className="flex items-start gap-2 text-sm text-slate-600">
            <Check className="mt-0.5 h-4 w-4 shrink-0 text-emerald-500" />
            <span>{f}</span>
          </li>
        ))}
      </ul>
      <div className={`rounded-xl border py-2 text-center text-sm font-semibold ${isCurrent ? 'border-slate-200 bg-slate-100 text-slate-500' : highlight ? 'border-red-200 bg-red-50 text-red-600' : 'border-slate-200 bg-slate-50 text-slate-600'}`}>
        {isCurrent ? 'Paket Saat Ini' : 'Tersedia'}
      </div>
    </div>
  );
}
