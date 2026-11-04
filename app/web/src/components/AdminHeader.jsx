"use client";

import Link from "next/link";
import { Menu, Store } from "lucide-react";

export default function AdminHeader({ onMenuClick }) {
  return (
    <header className="sticky top-0 z-30 flex h-[76px] items-center justify-between border-b border-gray-200 bg-white px-4 sm:px-6 lg:px-8">
      <div className="flex items-center gap-3">
        <button
          type="button"
          onClick={onMenuClick}
          className="rounded-lg border border-gray-200 p-2 text-gray-600 hover:bg-gray-50 md:hidden"
          aria-label="Open navigation menu"
        >
          <Menu className="size-5" />
        </button>
        <div>
          <p className="text-sm font-semibold text-gray-900">
            Panel Operasional
          </p>
          <p className="hidden text-xs text-gray-500 sm:block">
            UD. Klampis Depo · Surabaya
          </p>
        </div>
      </div>
      <Link
        href="/"
        className="inline-flex min-h-10 items-center gap-2 rounded-lg border border-gray-200 bg-white px-3 text-sm font-medium text-gray-700 transition-colors hover:border-red-200 hover:bg-red-50 hover:text-red-700"
      >
        <Store aria-hidden="true" className="size-4" />
        <span className="hidden sm:inline">Lihat Toko</span>
      </Link>
    </header>
  );
}
