import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { login } from "../services/authService";
import { toast } from "react-hot-toast";
import { Lock, User, ArrowRight, Loader2, Eye, EyeOff } from "lucide-react";
import Input from "../components/common/Input";

export default function Login() {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [loading, setLoading] = useState(false);
  const navigate = useNavigate();

  const handleLogin = async (e) => {
    e.preventDefault();
    setLoading(true);
    try {
      const { user } = await login(username, password);

      // Block non-authorized logins (cashier, etc.)
      if (user.role !== "admin" && user.role !== "owner" && user.role !== "dev") {
        localStorage.clear();
        toast.error("Akses ditolak. Hanya Admin dan Owner yang dapat login ke dashboard web.");
        setLoading(false);
        return;
      }

      toast.success(`Welcome back, ${user.username || "User"}!`);

      if (user.role === "admin") {
        navigate("/cash-sessions");
      } else {
        navigate("/dashboard");
      }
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
    <div className="min-h-screen w-full flex items-center justify-center bg-[#f5f5f7] p-4 font-['Inter']">
      <div className="w-full max-w-md bg-white border border-gray-200 rounded-xl shadow-sm p-8 sm:p-10">
        <div className="mb-8 text-center">
          <div className="inline-flex items-center justify-center w-14 h-14 bg-red-600 rounded-xl shadow-sm mb-4">
            <Lock className="w-7 h-7 text-white" />
          </div>
          <h1 className="text-2xl font-extrabold text-gray-900 tracking-tight mb-1">
            KlampisDepo
          </h1>
          <p className="text-gray-500 text-xs font-medium">
            Portal Kelola Toko & Inventori
          </p>
        </div>

        <form onSubmit={handleLogin} className="space-y-5">
          <div className="space-y-4">
            <Input
              label="Username"
              icon={User}
              type="text"
              placeholder="Masukkan username"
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
                placeholder="Masukkan password"
                autoComplete="current-password"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                required
                aria-label="Password"
              />
              <button
                type="button"
                onClick={() => setShowPassword(!showPassword)}
                className="absolute top-8 right-3 flex items-center text-gray-400 hover:text-gray-600 transition-colors"
                aria-label={showPassword ? "Sembunyikan password" : "Tampilkan password"}
              >
                {showPassword ? (
                  <EyeOff className="h-4 w-4" />
                ) : (
                  <Eye className="h-4 w-4" />
                )}
              </button>
            </div>
          </div>

          <button
            type="submit"
            disabled={loading}
            className="w-full bg-red-600 hover:bg-red-700 text-white font-bold py-2.5 px-4 rounded-lg shadow-sm transition-colors flex items-center justify-center gap-2 text-sm disabled:opacity-50 disabled:cursor-not-allowed mt-2"
          >
            {loading ? (
              <Loader2 className="w-4 h-4 animate-spin" />
            ) : (
              <>
                <span>Masuk</span>
                <ArrowRight className="w-4 h-4" />
              </>
            )}
          </button>
        </form>

        <p className="mt-8 text-center text-xs text-gray-400">
          UD. Klampis Depo &bull; Sistem Kasir & Inventori
        </p>
      </div>
    </div>
  );
}
