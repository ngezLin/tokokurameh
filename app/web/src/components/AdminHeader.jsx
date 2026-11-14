"use client";

import Link from "next/link";
import { Menu, Store } from "lucide-react";

export default function AdminHeader({ onMenuClick }) {
  return (
    <header className="sticky top-0 z-30 flex h-[76px] items-center justify-between border-b border-[#e8ecf2] bg-white/80 px-4 backdrop-blur-md sm:px-6 lg:px-8">
      <div className="flex items-center gap-3">
        <button
          type="button"
          onClick={onMenuClick}
          className="rounded-xl border border-[#e2e7ef] p-2 text-slate-600 transition-colors hover:bg-slate-50 md:hidden"
          aria-label="Open navigation menu"
        >
          <Menu className="size-5" />
        </button>
        <div>
          <p className="text-sm font-bold tracking-tight text-slate-900">
            Panel Operasional
          </p>
          <p className="hidden text-xs text-slate-500 sm:block">
            UD. Klampis Depo · Surabaya
          </p>
        </div>
      </div>
      <Link
        href="/"
        className="inline-flex min-h-10 items-center gap-2 rounded-xl border border-[#e2e7ef] bg-white px-3 text-sm font-semibold text-slate-700 transition-colors hover:border-red-200 hover:bg-red-50 hover:text-red-700"
      >
        <Store aria-hidden="true" className="size-4" />
        <span className="hidden sm:inline">Lihat Toko</span>
      </Link>
    </header>
  );
}
