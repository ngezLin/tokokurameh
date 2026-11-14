"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { login } from "../services/authService";
import { toast } from "react-hot-toast";
import {
  Lock,
  User,
  ArrowRight,
  Loader2,
  Eye,
  EyeOff,
  Store,
} from "lucide-react";
import Input from "../components/common/Input";

export default function Login() {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [loading, setLoading] = useState(false);
  const router = useRouter();

  const handleLogin = async (e) => {
    e.preventDefault();
    setLoading(true);
    try {
      const { user } = await login(username, password);

      // Block non-authorized logins (cashier, etc.)
      if (user.role !== "admin" && user.role !== "owner" && user.role !== "dev") {
        localStorage.clear();
        toast.error(
          "Access denied. Only Admin and Owner can sign in to the web dashboard.",
        );
        setLoading(false);
        return;
      }

      toast.success(`Welcome back, ${user.username || "User"}!`);
      router.push("/dashboard");
    } catch (err) {
      toast.error(
        err.response?.data?.error ||
          "Login failed. Please check your credentials.",
      );
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="admin-app relative flex min-h-screen w-full items-center justify-center overflow-hidden bg-[#f1f3f7] p-4">
      {/* Soft brand glow background */}
      <div className="pointer-events-none absolute -top-32 -right-24 h-80 w-80 rounded-full bg-red-500/10 blur-3xl" />
      <div className="pointer-events-none absolute -bottom-32 -left-24 h-80 w-80 rounded-full bg-red-500/10 blur-3xl" />

      <div className="relative w-full max-w-md">
        {/* Brand */}
        <div className="mb-6 flex flex-col items-center text-center">
          <div className="mb-4 inline-flex size-14 items-center justify-center rounded-2xl bg-red-600 text-white shadow-lg shadow-red-600/25">
            <Store className="size-7" />
          </div>
          <h1 className="text-2xl font-extrabold tracking-tight text-slate-900">
            Tokoku Rameh
          </h1>
          <p className="mt-1 text-xs font-semibold uppercase tracking-[0.16em] text-slate-400">
            UD. Klampis Depo · Surabaya
          </p>
        </div>

        {/* Card */}
        <div className="rounded-2xl border border-[#e8ecf2] bg-white p-7 shadow-[0_1px_2px_rgba(15,23,42,0.04),0_30px_60px_-30px_rgba(15,23,42,0.28)] sm:p-8">
          <div className="mb-6">
            <h2 className="text-lg font-bold tracking-tight text-slate-900">
              Masuk ke Panel
            </h2>
            <p className="mt-0.5 text-sm text-slate-500">
              Portal manajemen toko & inventori
            </p>
          </div>

          <form onSubmit={handleLogin} className="space-y-4">
            <Input
              label="Username"
              icon={User}
              type="text"
              placeholder="Enter username"
              autoComplete="username"
              value={username}
              onChange={(e) => setUsername(e.target.value)}
              required
              aria-label="Username"
            />

            <div className="relative">
              <Input
                label="Password"
                icon={Lock}
                type={showPassword ? "text" : "password"}
                placeholder="Enter password"
                autoComplete="current-password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
                aria-label="Password"
              />
              <button
                type="button"
                onClick={() => setShowPassword(!showPassword)}
                className="absolute right-3 top-[38px] flex items-center text-slate-400 transition-colors hover:text-slate-600"
                aria-label={showPassword ? "Hide password" : "Show password"}
              >
                {showPassword ? (
                  <EyeOff className="h-4 w-4" />
                ) : (
                  <Eye className="h-4 w-4" />
                )}
              </button>
            </div>

            <button
              type="submit"
              disabled={loading}
              className="mt-2 flex w-full items-center justify-center gap-2 rounded-xl bg-red-600 px-4 py-2.5 text-sm font-bold text-white shadow-sm shadow-red-600/25 transition-colors hover:bg-red-700 disabled:cursor-not-allowed disabled:opacity-50"
            >
              {loading ? (
                <Loader2 className="h-4 w-4 animate-spin" />
              ) : (
                <>
                  <span>Sign In</span>
                  <ArrowRight className="h-4 w-4" />
                </>
              )}
            </button>
          </form>
        </div>

        <p className="mt-8 text-center text-xs text-slate-400">
          Tokoku Rameh &bull; POS & Inventory System
        </p>
      </div>
    </div>
  );
}
