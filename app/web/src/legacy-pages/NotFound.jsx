"use client";

import Link from "next/link";
import { motion } from "framer-motion";
import { Home } from "lucide-react";

export default function NotFound() {
  return (
    <div className="admin-app relative flex min-h-screen flex-col items-center justify-center overflow-hidden bg-[#f1f3f7] p-4 text-center">
      <div className="pointer-events-none absolute -top-32 -right-24 h-80 w-80 rounded-full bg-red-500/10 blur-3xl" />
      <div className="pointer-events-none absolute -bottom-32 -left-24 h-80 w-80 rounded-full bg-red-500/10 blur-3xl" />

      <motion.div
        initial={{ opacity: 0, y: 12 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.4 }}
        className="relative w-full max-w-md rounded-2xl border border-[#e8ecf2] bg-white p-10 shadow-[0_1px_2px_rgba(15,23,42,0.04),0_30px_60px_-30px_rgba(15,23,42,0.28)]"
      >
        <p className="text-7xl font-extrabold tracking-tight text-red-600">404</p>
        <h1 className="mt-4 text-xl font-bold tracking-tight text-slate-900">
          Halaman Tidak Ditemukan
        </h1>
        <p className="mt-2 text-sm text-slate-500">
          Halaman yang Anda cari tidak tersedia atau sudah dipindahkan.
        </p>
        <Link
          href="/"
          className="mt-6 inline-flex items-center justify-center gap-2 rounded-xl bg-red-600 px-6 py-2.5 text-sm font-semibold text-white shadow-sm shadow-red-600/25 transition-colors hover:bg-red-700"
        >
          <Home className="h-4 w-4" />
          Kembali ke Beranda
        </Link>
      </motion.div>
    </div>
  );
}
