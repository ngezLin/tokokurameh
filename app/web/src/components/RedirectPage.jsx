"use client";

import { useEffect } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";

export default function RedirectPage({ destination }) {
  const router = useRouter();

  useEffect(() => {
    router.replace(destination);
  }, [destination, router]);

  return (
    <main className="flex min-h-screen items-center justify-center bg-gray-50 p-6">
      <p className="text-sm text-gray-600">
        Redirecting…{" "}
        <Link
          href={destination}
          className="font-semibold text-red-700 underline underline-offset-2"
        >
          Continue
        </Link>
      </p>
    </main>
  );
}
