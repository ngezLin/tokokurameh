"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { ShieldAlert, LogOut, LogIn } from "lucide-react";
import { logout } from "../services/authService";

export default function Unauthorized() {
  const router = useRouter();

  const handleLogout = () => {
    logout();
    router.replace("/login");
  };

  return (
    <div className="admin-app relative flex min-h-screen flex-col items-center justify-center overflow-hidden bg-[#f1f3f7] p-4 text-center">
      <div className="pointer-events-none absolute -top-32 -right-24 h-80 w-80 rounded-full bg-red-500/10 blur-3xl" />
      <div className="pointer-events-none absolute -bottom-32 -left-24 h-80 w-80 rounded-full bg-red-500/10 blur-3xl" />

      <div className="relative w-full max-w-md rounded-2xl border border-[#e8ecf2] bg-white p-10 shadow-[0_1px_2px_rgba(15,23,42,0.04),0_30px_60px_-30px_rgba(15,23,42,0.28)]">
        <div className="mx-auto mb-4 flex size-14 items-center justify-center rounded-2xl bg-red-50 text-red-600 ring-1 ring-red-100">
          <ShieldAlert className="h-7 w-7" />
        </div>
        <h1 className="text-xl font-bold tracking-tight text-slate-900">
          Akses Ditolak
        </h1>
        <p className="mt-2 text-sm text-slate-500">
          Anda tidak memiliki izin untuk membuka halaman ini.
        </p>
        <div className="mt-6 flex flex-col justify-center gap-3 sm:flex-row">
          <Link
            href="/login"
            className="inline-flex items-center justify-center gap-2 rounded-xl bg-red-600 px-5 py-2.5 text-sm font-semibold text-white shadow-sm shadow-red-600/25 transition-colors hover:bg-red-700"
          >
            <LogIn className="h-4 w-4" />
            Ke Halaman Login
          </Link>
          <button
            onClick={handleLogout}
            className="inline-flex items-center justify-center gap-2 rounded-xl border border-[#dfe4ec] bg-white px-5 py-2.5 text-sm font-semibold text-slate-700 shadow-sm transition-colors hover:bg-slate-50"
          >
            <LogOut className="h-4 w-4" />
            Keluar
          </button>
        </div>
      </div>
    </div>
  );
}
