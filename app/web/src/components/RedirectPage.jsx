"use client";

import { useEffect } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { Loader2 } from "lucide-react";

export default function RedirectPage({ destination }) {
  const router = useRouter();

  useEffect(() => {
    router.replace(destination);
  }, [destination, router]);

  return (
    <main className="admin-app flex min-h-screen items-center justify-center bg-[#f1f3f7] p-6">
      <div className="flex flex-col items-center gap-3 rounded-2xl border border-[#e8ecf2] bg-white px-8 py-6 text-center shadow-[0_1px_2px_rgba(15,23,42,0.04),0_16px_34px_-24px_rgba(15,23,42,0.18)]">
        <Loader2 className="h-6 w-6 animate-spin text-red-600" />
        <p className="text-sm text-slate-600">
          Mengalihkan…{" "}
          <Link
            href={destination}
            className="font-semibold text-red-600 underline underline-offset-2 hover:text-red-700"
          >
            Lanjutkan
          </Link>
        </p>
      </div>
    </main>
  );
}
