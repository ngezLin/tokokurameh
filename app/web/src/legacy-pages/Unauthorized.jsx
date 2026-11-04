"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { logout } from "../services/authService";

export default function Unauthorized() {
  const router = useRouter();

  const handleLogout = () => {
    logout();
    router.replace("/login");
  };

  return (
    <div className="flex flex-col items-center justify-center h-screen bg-gray-100">
      <h1 className="text-3xl font-bold mb-4">Unauthorized</h1>
      <p className="mb-4">You do not have access to this page.</p>
      <div className="flex gap-3">
        <Link href="/login" className="bg-red-600 hover:bg-red-700 text-white px-5 py-2 rounded-lg font-semibold text-sm transition-colors shadow-sm">
          Go to Login
        </Link>
        <button
          onClick={handleLogout}
          className="bg-white hover:bg-gray-50 text-gray-700 border border-gray-300 px-5 py-2 rounded-lg font-semibold text-sm transition-colors shadow-sm"
        >
          Logout
        </button>
      </div>
    </div>
  );
}
