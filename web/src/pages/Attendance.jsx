"use client";

import { useState, useEffect } from "react";
import { attendanceService } from "../services/attendanceService";
import { userService } from "../services/userService";
import { Users } from "lucide-react";
import toast from "react-hot-toast";

export default function Attendance() {
  const [activeTab, setActiveTab] = useState("today");
  const [todayAttendance, setTodayAttendance] = useState([]);
  const [allAttendance, setAllAttendance] = useState([]);
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState(null);

  // Form state
  const [formData, setFormData] = useState({
    user_id: "",
    status: "present",
    note: "",
  });

  useEffect(() => {
    if (activeTab === "today") {
      fetchTodayAttendance();
    } else if (activeTab === "history") {
      fetchAllAttendance();
    }
  }, [activeTab]);

  const fetchTodayAttendance = async () => {
    setLoading(true);
    setError(null);
    try {
      const data = await attendanceService.getTodayAttendance();
      setTodayAttendance(data);
    } catch (err) {
      setError("Failed to fetch today's attendance");
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  const fetchAllAttendance = async () => {
    setLoading(true);
    setError(null);
    try {
      const data = await attendanceService.getAttendanceHistory();
      setAllAttendance(data);
    } catch (err) {
      setError("Failed to fetch attendance history");
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    setError(null);

    try {
      await attendanceService.createAttendance({
        user_id: Number.parseInt(formData.user_id),
        status: formData.status,
        note: formData.note,
      });

      // Reset form
      setFormData({ user_id: "", status: "present", note: "" });

      // Refresh data
      fetchTodayAttendance();
      toast.success("Presensi berhasil dicatat!");
    } catch (err) {
      setError(err.response?.data?.error || "Failed to create attendance");
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  const formatDate = (dateString) => {
    return new Date(dateString).toLocaleString("id-ID", {
      year: "numeric",
      month: "short",
      day: "numeric",
      hour: "2-digit",
      minute: "2-digit",
    });
  };

  const getStatusBadge = (status) => {
    const styles = {
      present: "bg-emerald-50 text-emerald-700 border border-emerald-200",
      absent: "bg-red-50 text-red-700 border border-red-200",
      sick: "bg-amber-50 text-amber-700 border border-amber-200",
      leave: "bg-blue-50 text-blue-700 border border-blue-200",
    };
    return styles[status] || "bg-gray-100 text-gray-700 border border-gray-200";
  };

  useEffect(() => {
    let isMounted = true;

    async function loadUsers() {
      try {
        const data = await userService.getUsers();
        if (isMounted) setUsers(data || []);
      } catch (err) {
        console.error("Failed to fetch users:", err);
        if (isMounted) setError("Failed to load users");
      }
    }

    loadUsers();
    return () => {
      isMounted = false;
    };
  }, []);

  return (
    <div className="p-4 sm:p-6 lg:p-8 max-w-7xl mx-auto space-y-6">
      <div>
        <div className="flex items-center gap-3 mb-1">
          <div className="p-2 rounded-lg bg-red-50 border border-red-100 text-red-600">
            <Users className="w-6 h-6" />
          </div>
          <h1 className="text-2xl font-bold text-gray-900 tracking-tight">
            Presensi Karyawan
          </h1>
        </div>
        <p className="text-sm text-gray-500">
          Catat kehadiran pegawai dan pantau riwayat presensi harian.
        </p>
      </div>

      {/* Create Attendance Form */}
      <div className="bg-white rounded-lg shadow-sm p-6 border border-gray-200">
        <h2 className="text-base font-bold mb-4 text-gray-900">
          Catat Kehadiran Baru
        </h2>
        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
            <div>
              <label className="block text-xs font-semibold text-gray-700 uppercase tracking-wider mb-1.5">
                Karyawan
              </label>
              <select
                value={formData.user_id}
                onChange={(e) =>
                  setFormData({ ...formData, user_id: e.target.value })
                }
                className="w-full bg-white border border-gray-300 rounded-lg px-3 py-2 text-sm text-gray-900 focus:outline-none focus:border-red-500 focus:ring-1 focus:ring-red-500 transition-all"
                required
              >
                <option value="">Pilih Karyawan</option>
                {users.map((user) => (
                  <option key={user.id} value={user.id}>
                    {user.username} ({user.role})
                  </option>
                ))}
              </select>
            </div>

            <div>
              <label className="block text-xs font-semibold text-gray-700 uppercase tracking-wider mb-1.5">
                Status Kehadiran
              </label>
              <select
                value={formData.status}
                onChange={(e) =>
                  setFormData({ ...formData, status: e.target.value })
                }
                className="w-full bg-white border border-gray-300 rounded-lg px-3 py-2 text-sm text-gray-900 focus:outline-none focus:border-red-500 focus:ring-1 focus:ring-red-500 transition-all"
                required
              >
                <option value="present">Hadir (Present)</option>
                <option value="absent">Absen (Absent)</option>
                <option value="sick">Sakit (Sick)</option>
                <option value="leave">Izin / Cuti (Leave)</option>
              </select>
            </div>

            <div>
              <label className="block text-xs font-semibold text-gray-700 uppercase tracking-wider mb-1.5">
                Catatan (Opsional)
              </label>
              <input
                type="text"
                value={formData.note}
                onChange={(e) =>
                  setFormData({ ...formData, note: e.target.value })
                }
                placeholder="Contoh: Izin terlambat"
                className="w-full bg-white border border-gray-300 rounded-lg px-3 py-2 text-sm text-gray-900 focus:outline-none focus:border-red-500 focus:ring-1 focus:ring-red-500 transition-all"
              />
            </div>
          </div>

          <button
            type="submit"
            disabled={loading || users.length === 0 || !formData.user_id}
            className="bg-red-600 hover:bg-red-700 text-white px-5 py-2 rounded-lg text-sm font-semibold transition-all shadow-sm disabled:opacity-50 disabled:cursor-not-allowed"
          >
            {loading ? "Menyimpan..." : "Simpan Presensi"}
          </button>
        </form>
        {error && !error.includes("not logged in as admin") && (
          <div className="mt-4 bg-red-50 text-red-700 p-3 rounded-lg border border-red-200 text-sm">
            {error}
          </div>
        )}
        {users.length === 0 && (
          <p className="mt-2 text-xs text-gray-500">
            Tidak ada data user. Pastikan Anda masuk sebagai akun dengan izin yang sesuai.
          </p>
        )}
      </div>

      {/* Tabs */}
      <div className="bg-white rounded-lg shadow-sm border border-gray-200 overflow-hidden">
        <div className="border-b border-gray-200 bg-gray-50/50">
          <div className="flex">
            <button
              onClick={() => setActiveTab("today")}
              className={`px-6 py-3 font-semibold text-xs uppercase tracking-wider transition-all border-b-2 ${
                activeTab === "today"
                  ? "border-red-600 text-red-600 bg-white font-bold"
                  : "border-transparent text-gray-500 hover:text-gray-900"
              }`}
            >
              Hari Ini
            </button>
            <button
              onClick={() => setActiveTab("history")}
              className={`px-6 py-3 font-semibold text-xs uppercase tracking-wider transition-all border-b-2 ${
                activeTab === "history"
                  ? "border-red-600 text-red-600 bg-white font-bold"
                  : "border-transparent text-gray-500 hover:text-gray-900"
              }`}
            >
              Riwayat
            </button>
          </div>
        </div>

        <div className="p-6">
          {loading ? (
            <div className="text-center py-8 text-gray-500 text-sm">Memuat data...</div>
          ) : activeTab === "today" ? (
            <div>
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-base font-bold text-gray-900">
                  Daftar Hadir Hari Ini
                </h3>
                <span className="bg-red-50 text-red-600 border border-red-200 text-xs px-2.5 py-0.5 rounded-full font-semibold">
                  {todayAttendance.length} Data
                </span>
              </div>
              {todayAttendance.length === 0 ? (
                <p className="text-gray-500 text-center py-12 text-sm italic">
                  Belum ada catatan presensi untuk hari ini
                </p>
              ) : (
                <div className="overflow-x-auto">
                  <table className="w-full text-left">
                    <thead className="bg-gray-50 text-gray-600 border-b border-gray-200">
                      <tr>
                        <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                          Karyawan
                        </th>
                        <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                          Role
                        </th>
                        <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                          Status
                        </th>
                        <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                          Catatan
                        </th>
                        <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                          Waktu
                        </th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-gray-100 text-sm">
                      {todayAttendance.map((record) => (
                        <tr
                          key={record.id}
                          className="hover:bg-gray-50/80 transition-colors"
                        >
                          <td className="px-6 py-3 font-medium text-gray-900">
                            {record.user?.username || "-"}
                          </td>
                          <td className="px-6 py-3 text-gray-600 capitalize">
                            {record.user?.role || "-"}
                          </td>
                          <td className="px-6 py-3">
                            <span
                              className={`px-2.5 py-0.5 rounded-full text-xs font-semibold ${getStatusBadge(
                                record.status,
                              )}`}
                            >
                              {record.status}
                            </span>
                          </td>
                          <td className="px-6 py-3 text-gray-600">
                            {record.note || "-"}
                          </td>
                          <td className="px-6 py-3 text-gray-500 text-xs">
                            {formatDate(record.created_at)}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          ) : (
            <div>
              <div className="flex items-center justify-between mb-4">
                <h3 className="text-base font-bold text-gray-900">
                  Riwayat Presensi
                </h3>
                <span className="bg-gray-100 text-gray-600 border border-gray-200 text-xs px-2.5 py-0.5 rounded-full font-semibold">
                  {allAttendance.length} Data
                </span>
              </div>
              {allAttendance.length === 0 ? (
                <p className="text-gray-500 text-center py-12 text-sm italic">
                  Tidak ada riwayat presensi
                </p>
              ) : (
                <div className="overflow-x-auto">
                  <table className="w-full text-left">
                    <thead className="bg-gray-50 text-gray-600 border-b border-gray-200">
                      <tr>
                        <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                          Tanggal
                        </th>
                        <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                          Karyawan
                        </th>
                        <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                          Role
                        </th>
                        <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                          Status
                        </th>
                        <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                          Catatan
                        </th>
                      </tr>
                    </thead>
                    <tbody className="divide-y divide-gray-100 text-sm">
                      {allAttendance.map((record) => (
                        <tr
                          key={record.id}
                          className="hover:bg-gray-50/80 transition-colors"
                        >
                          <td className="px-6 py-3 text-gray-900 font-medium text-xs">
                            {formatDate(record.date)}
                          </td>
                          <td className="px-6 py-3 text-gray-900 font-medium">
                            {record.user?.username || "-"}
                          </td>
                          <td className="px-6 py-3 text-gray-600 capitalize">
                            {record.user?.role || "-"}
                          </td>
                          <td className="px-6 py-3">
                            <span
                              className={`px-2.5 py-0.5 rounded-full text-xs font-semibold ${getStatusBadge(
                                record.status,
                              )}`}
                            >
                              {record.status}
                            </span>
                          </td>
                          <td className="px-6 py-3 text-gray-600">
                            {record.note || "-"}
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              )}
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
