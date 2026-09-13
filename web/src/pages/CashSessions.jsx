import React, { useState, useEffect, useCallback } from "react";
import cashSessionService from "../services/cashSessionService";
import { formatCurrency } from "../utils/format";
import toast from "react-hot-toast";
import {
  Banknote,
  Calculator,
  Wallet,
  CheckCircle2,
  AlertTriangle,
  History,
  CalendarDays,
} from "lucide-react";
import StatCard from "../components/common/StatCard";
import Card from "../components/common/Card";
import Button from "../components/common/Button";

export default function CashSessions() {
  const [session, setSession] = useState(null);
  const [loading, setLoading] = useState(true);
  const [inputCash, setInputCash] = useState("");
  const [loadingAction, setLoadingAction] = useState(false);

  // History State
  const [history, setHistory] = useState([]);
  const [historyLoading, setHistoryLoading] = useState(false);
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [startDate, setStartDate] = useState("");
  const [endDate, setEndDate] = useState("");

  const fetchCurrentSession = useCallback(async () => {
    setLoading(true);
    try {
      const response = await cashSessionService.getCurrentSession();
      setSession(response.data);
    } catch (error) {
      if (error.response && error.response.status === 404) {
        setSession(null);
      } else {
        console.error("Error fetching session:", error);
        toast.error("Gagal mengambil data sesi kas.");
      }
    } finally {
      setLoading(false);
    }
  }, []);

  const fetchHistory = useCallback(async () => {
    setHistoryLoading(true);
    try {
      const response = await cashSessionService.getHistory({
        page,
        page_size: 5,
        start_date: startDate,
        end_date: endDate,
      });
      setHistory(response.data.data);
      setTotalPages(response.data.total_pages);
    } catch (error) {
      console.error("Error fetching history:", error);
      toast.error("Gagal mengambil riwayat sesi.");
    } finally {
      setHistoryLoading(false);
    }
  }, [page, startDate, endDate]);

  useEffect(() => {
    fetchCurrentSession();
    fetchHistory();
  }, [fetchCurrentSession, fetchHistory]);

  const handleOpenSession = async (e) => {
    e.preventDefault();
    if (!inputCash || inputCash < 0) {
      toast.error("Masukkan jumlah uang modal yang valid.");
      return;
    }

    setLoadingAction(true);
    try {
      const response = await cashSessionService.openSession(
        parseFloat(inputCash),
      );
      setSession(response.data);
      toast.success("Sesi kas berhasil dibuka!");
      setInputCash("");
    } catch (error) {
      console.error("Error opening session:", error);
      toast.error(error.response?.data?.error || "Gagal membuka sesi kas.");
    } finally {
      setLoadingAction(false);
    }
  };

  const handleCloseSession = async (e) => {
    e.preventDefault();
    if (!inputCash || inputCash < 0) {
      toast.error("Masukkan jumlah uang akhir yang valid.");
      return;
    }

    setLoadingAction(true);
    try {
      const response = await cashSessionService.closeSession(
        parseFloat(inputCash),
      );
      setSession(response.data);
      toast.success("Sesi kas berhasil ditutup!");
      setInputCash("");
    } catch (error) {
      console.error("Error closing session:", error);
      toast.error(error.response?.data?.error || "Gagal menutup sesi kas.");
    } finally {
      setLoadingAction(false);
    }
  };

  const formatDate = (dateString) => {
    return new Date(dateString).toLocaleString("id-ID", {
      dateStyle: "medium",
      timeStyle: "short",
    });
  };

  if (loading) {
    return (
      <div className="flex flex-col items-center justify-center min-h-[60vh]">
        <div className="animate-spin rounded-full h-8 w-8 border-3 border-red-600 border-t-transparent"></div>
        <p className="mt-3 text-sm text-gray-500">
          Menyiapkan manajemen kas...
        </p>
      </div>
    );
  }

  return (
    <div className="p-4 sm:p-6 lg:p-8 max-w-5xl mx-auto space-y-6">
      <div>
        <div className="flex items-center gap-3 mb-1">
          <div className="p-2 rounded-lg bg-red-50 border border-red-100 text-red-600">
            <Wallet className="w-6 h-6" />
          </div>
          <h1 className="text-2xl font-bold text-gray-900 tracking-tight">
            Manajemen Sesi Kas
          </h1>
        </div>
        <p className="text-sm text-gray-500">
          Buka atau tutup sesi kasir untuk melacak mutasi dana.
        </p>
      </div>

      {!session || session.status === "closed" ? (
        <Card
          title="Buka Sesi Baru"
          subtitle="Mulai sesi transaksi dengan modal awal"
        >
          <div className="max-w-md">
            {session && session.status === "closed" && (
              <div className="mb-6 p-4 bg-amber-50 border border-amber-200 rounded-lg text-amber-800 flex items-start gap-3">
                <AlertTriangle className="w-5 h-5 flex-shrink-0 mt-0.5 text-amber-600" />
                <div className="text-sm">
                  <p className="font-bold uppercase tracking-wider mb-0.5">
                    Sesi Sebelumnya Selesai
                  </p>
                  <p className="text-xs text-amber-700">
                    Silakan masukkan modal awal baru untuk mulai berjualan lagi.
                  </p>
                </div>
              </div>
            )}

            <form onSubmit={handleOpenSession} className="space-y-4">
              <div>
                <label className="block text-gray-700 text-xs font-semibold uppercase tracking-wider mb-2">
                  Modal Awal (Tunai)
                </label>
                <div className="relative group">
                  <span className="absolute left-3.5 top-2.5 text-gray-500 font-bold group-focus-within:text-red-600 transition-colors">
                    Rp
                  </span>
                  <input
                    type="number"
                    value={inputCash}
                    onChange={(e) => setInputCash(e.target.value)}
                    className="w-full bg-white text-gray-900 border border-gray-300 rounded-lg py-2.5 pl-11 pr-4 focus:outline-none focus:border-red-500 focus:ring-1 focus:ring-red-500 transition-all font-mono text-base"
                    placeholder="0"
                    required
                    min="0"
                  />
                </div>
              </div>

              <Button
                type="submit"
                loading={loadingAction}
                fullWidth
                size="md"
                icon={CheckCircle2}
              >
                Buka Sesi Sekarang
              </Button>
            </form>
          </div>
        </Card>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
          <Card
            title="Sesi Aktif"
            subtitle={`Dimulai ${new Date(session.OpenedAt).toLocaleString("id-ID")}`}
          >
            <div className="space-y-4">
              <StatCard
                label="Modal Awal"
                value={formatCurrency(session.OpeningCash)}
                icon={Banknote}
                colorClass="text-emerald-600"
              />
              <div className="p-4 bg-emerald-50 rounded-lg border border-emerald-200 flex items-center justify-between">
                <div>
                  <p className="text-gray-500 text-xs font-semibold uppercase tracking-wider">
                    Status Kasir
                  </p>
                  <div className="flex items-center gap-2 text-emerald-700 font-bold text-lg mt-0.5">
                    <span className="w-2.5 h-2.5 rounded-full bg-emerald-500 animate-pulse"></span>
                    AKTIF BERJALAN
                  </div>
                </div>
              </div>
            </div>
          </Card>

          <Card
            title="Tutup Sesi"
            subtitle="Hitung uang fisik di laci saat ini"
          >
            <form onSubmit={handleCloseSession} className="space-y-4">
              <div>
                <label className="block text-gray-700 text-xs font-semibold uppercase tracking-wider mb-2">
                  Uang Tunai Akhir (Fisik)
                </label>
                <div className="relative group">
                  <span className="absolute left-3.5 top-2.5 text-gray-500 font-bold group-focus-within:text-red-600 transition-colors">
                    Rp
                  </span>
                  <input
                    type="number"
                    value={inputCash}
                    onChange={(e) => setInputCash(e.target.value)}
                    className="w-full bg-white text-gray-900 border border-gray-300 rounded-lg py-2.5 pl-11 pr-4 focus:outline-none focus:border-red-500 focus:ring-1 focus:ring-red-500 transition-all font-mono text-base"
                    placeholder="Total uang kas"
                    required
                    min="0"
                  />
                </div>
              </div>

              <Button
                type="submit"
                variant="danger"
                loading={loadingAction}
                fullWidth
                size="md"
                icon={Calculator}
              >
                Tutup Sesi & Hitung
              </Button>
            </form>
          </Card>
        </div>
      )}

      {session && session.status === "closed" && (
        <Card
          title="Ringkasan Penutupan"
        >
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
            <StatCard
              label="Modal Awal"
              value={formatCurrency(session.OpeningCash)}
              icon={Banknote}
              colorClass="text-gray-700"
            />
            <StatCard
              label="Uang Masuk"
              value={formatCurrency(session.TotalCashIn)}
              icon={CheckCircle2}
              colorClass="text-emerald-600"
            />
            <StatCard
              label="Total Kembali"
              value={formatCurrency(session.TotalChange)}
              icon={AlertTriangle}
              colorClass="text-amber-600"
            />

            <div className="sm:col-span-2 lg:col-span-3 h-px bg-gray-100 my-1"></div>

            <StatCard
              label="Estimasi Sistem"
              value={formatCurrency(session.ExpectedCash)}
              icon={Calculator}
              colorClass="text-blue-600"
            />
            <StatCard
              label="Uang Fisik"
              value={formatCurrency(session.ClosingCash || 0)}
              icon={Banknote}
              colorClass="text-gray-900"
            />

            <div
              className={`p-5 rounded-lg border ${session.Difference === 0 ? "bg-emerald-50 border-emerald-200 text-emerald-800" : "bg-red-50 border-red-200 text-red-800"}`}
            >
              <p className="text-xs font-semibold uppercase tracking-wider mb-1 opacity-70">
                Selisih
              </p>
              <p className="text-2xl font-bold font-mono">
                {formatCurrency(session.Difference || 0)}
              </p>
              {session.Difference !== undefined && session.Difference !== 0 && (
                <p className="text-xs mt-1 font-medium">
                  {session.Difference > 0
                    ? "Ada kelebihan uang di kasir"
                    : "Ada kekurangan uang di kasir"}
                </p>
              )}
            </div>
          </div>

          <div className="mt-6 flex justify-end">
            <Button
              variant="secondary"
              onClick={() => {
                setSession(null);
                fetchHistory();
              }}
            >
              Selesai & Tutup Laporan
            </Button>
          </div>
        </Card>
      )}

      <div className="space-y-4">
        <div className="flex items-center gap-2">
          <History className="text-red-600 w-5 h-5" />
          <h2 className="text-lg font-bold text-gray-900">
            Riwayat Sesi
          </h2>
        </div>

        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          <div className="relative group">
            <CalendarDays className="absolute left-3 top-2.5 text-gray-400 group-focus-within:text-red-600 transition-colors w-4 h-4" />
            <input
              type="date"
              value={startDate}
              onChange={(e) => {
                setStartDate(e.target.value);
                setPage(1);
              }}
              className="w-full bg-white text-gray-900 border border-gray-300 rounded-lg py-2 pl-9 pr-3 text-sm focus:outline-none focus:border-red-500 focus:ring-1 focus:ring-red-500"
            />
          </div>
          <div className="relative group">
            <CalendarDays className="absolute left-3 top-2.5 text-gray-400 group-focus-within:text-red-600 transition-colors w-4 h-4" />
            <input
              type="date"
              value={endDate}
              onChange={(e) => {
                setEndDate(e.target.value);
                setPage(1);
              }}
              className="w-full bg-white text-gray-900 border border-gray-300 rounded-lg py-2 pl-9 pr-3 text-sm focus:outline-none focus:border-red-500 focus:ring-1 focus:ring-red-500"
            />
          </div>
        </div>

        <Card className="p-0 overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full text-left">
              <thead>
                <tr className="bg-gray-50 text-gray-600 border-b border-gray-200">
                  <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                    Waktu Buka
                  </th>
                  <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                    Waktu Tutup
                  </th>
                  <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider text-right">
                    Modal
                  </th>
                  <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider text-right">
                    Uang Akhir
                  </th>
                  <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider text-right">
                    Selisih
                  </th>
                  <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider text-center">
                    Status
                  </th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-100 text-sm">
                {historyLoading ? (
                  <tr>
                    <td colSpan="6" className="text-center py-10">
                      <div className="inline-block animate-spin rounded-full h-6 w-6 border-2 border-red-600 border-t-transparent"></div>
                    </td>
                  </tr>
                ) : history.length === 0 ? (
                  <tr>
                    <td
                      colSpan="6"
                      className="text-center py-10 text-gray-500 text-xs italic"
                    >
                      Tidak ada riwayat sesi ditemukan
                    </td>
                  </tr>
                ) : (
                  history.map((item) => (
                    <tr
                      key={item.ID}
                      className="hover:bg-gray-50/80 transition-colors"
                    >
                      <td className="px-6 py-3 font-medium text-gray-900">
                        {formatDate(item.OpenedAt)}
                      </td>
                      <td className="px-6 py-3 text-gray-600">
                        {item.ClosedAt ? formatDate(item.ClosedAt) : "-"}
                      </td>
                      <td className="px-6 py-3 text-right font-mono text-gray-700">
                        {formatCurrency(item.OpeningCash)}
                      </td>
                      <td className="px-6 py-3 text-right font-mono text-gray-700">
                        {item.ClosingCash
                          ? formatCurrency(item.ClosingCash)
                          : "-"}
                      </td>
                      <td
                        className={`px-6 py-3 text-right font-bold font-mono ${!item.Difference ? "text-gray-500" : item.Difference === 0 ? "text-emerald-600" : "text-red-600"}`}
                      >
                        {item.Difference !== undefined &&
                        item.Difference !== null
                          ? formatCurrency(item.Difference)
                          : "-"}
                      </td>
                      <td className="px-6 py-3 text-center">
                        <span
                          className={`px-2.5 py-1 rounded-md text-xs font-semibold uppercase tracking-wider border ${item.Status === "open" ? "bg-emerald-50 text-emerald-700 border-emerald-200" : "bg-gray-100 text-gray-600 border-gray-200"}`}
                        >
                          {item.Status === "open" ? "AKTIF" : "SELESAI"}
                        </span>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>

          {totalPages > 1 && (
            <div className="px-6 py-3 border-t border-gray-200 flex justify-between items-center bg-gray-50">
              <Button
                variant="ghost"
                size="sm"
                onClick={() => setPage((p) => Math.max(1, p - 1))}
                disabled={page === 1}
              >
                Prev
              </Button>
              <span className="text-xs font-semibold text-gray-500 uppercase tracking-wider">
                Hal {page} / {totalPages}
              </span>
              <Button
                variant="ghost"
                size="sm"
                onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
                disabled={page === totalPages}
              >
                Next
              </Button>
            </div>
          )}
        </Card>
      </div>
    </div>
  );
}
