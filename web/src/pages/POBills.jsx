import { useEffect, useState } from "react";
import { toast } from "react-hot-toast";
import { Skeleton } from "@mui/material";
import {
  CalendarClock,
  Plus,
  Search,
  Upload,
  Calendar,
  AlertCircle,
  CheckCircle2,
  Clock,
  Trash2,
  FileText,
  TrendingUp,
  Image as ImageIcon,
  Check,
  RefreshCw,
} from "lucide-react";
import {
  getPOBills,
  createPOBill,
  markAsPaid,
  deletePOBill,
  uploadReceipt,
} from "../services/poBillService";
import { BASE_URL } from "../services/api";
import { formatCurrency } from "../utils/format";
import Button from "../components/common/Button";
import Card from "../components/common/Card";
import StatCard from "../components/common/StatCard";
import Modal from "../components/common/Modal";
import Input from "../components/common/Input";
import ConfirmDialog from "../components/common/ConfirmDialog";

export default function POBills() {
  const [bills, setBills] = useState([]);
  const [loading, setLoading] = useState(true);
  const [activeTab, setActiveTab] = useState("pending"); // "pending" | "paid"
  const [searchTerm, setSearchTerm] = useState("");
  const [sortBy, setSortBy] = useState("due_date_asc");

  // Modals state
  const [isCreateOpen, setIsCreateOpen] = useState(false);
  const [isViewerOpen, setIsViewerOpen] = useState(false);
  const [selectedReceiptUrl, setSelectedReceiptUrl] = useState("");
  const [isDeleteOpen, setIsDeleteOpen] = useState(false);
  const [billToDelete, setBillToDelete] = useState(null);

  // Form state
  const [formValues, setFormValues] = useState({
    invoice_number: "",
    vendor_name: "",
    amount: "",
    received_date: new Date().toISOString().split("T")[0],
    due_date_type: "terms", // "terms" | "custom"
    payment_terms: "30", // "30" | "45" | "60" | "90" | "custom"
    custom_terms_days: "",
    custom_due_date: "",
    receipt_image: "",
    notes: "",
  });
  const [isUploading, setIsUploading] = useState(false);
  const [isSubmitting, setIsSubmitting] = useState(false);

  // Fetch PO Bills
  const fetchBills = async () => {
    setLoading(true);
    try {
      const data = await getPOBills("", ""); // Fetch all, we will filter in frontend or backend
      setBills(data || []);
    } catch (err) {
      console.error(err);
      toast.error("Gagal mengambil data tagihan PO");
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchBills();
  }, []);

  // Calculate Due Date based on form values
  const getCalculatedDueDate = () => {
    const { received_date, due_date_type, payment_terms, custom_terms_days, custom_due_date } = formValues;
    if (!received_date) return "";

    if (due_date_type === "custom") {
      return custom_due_date || "";
    }

    let daysToAdd = 30;
    if (payment_terms === "custom") {
      daysToAdd = parseInt(custom_terms_days) || 0;
    } else {
      daysToAdd = parseInt(payment_terms) || 30;
    }

    const recDate = new Date(received_date);
    recDate.setDate(recDate.getDate() + daysToAdd);
    return recDate.toISOString().split("T")[0];
  };

  const handleInputChange = (e) => {
    const { name, value } = e.target;
    setFormValues((prev) => ({ ...prev, [name]: value }));
  };

  const handleUploadImage = async (e) => {
    const file = e.target.files[0];
    if (!file) return;

    if (file.size > 5 * 1024 * 1024) {
      toast.error("Ukuran file terlalu besar (Maksimal 5MB)");
      return;
    }

    setIsUploading(true);
    try {
      const res = await uploadReceipt(file);
      setFormValues((prev) => ({ ...prev, receipt_image: res.url }));
      toast.success("Foto nota berhasil diunggah!");
    } catch (err) {
      console.error(err);
      toast.error("Gagal mengunggah foto nota");
    } finally {
      setIsUploading(false);
    }
  };

  const handleFormSubmit = async (e) => {
    e.preventDefault();
    const calculatedDueDate = getCalculatedDueDate();

    if (!calculatedDueDate) {
      toast.error("Harap tentukan tanggal jatuh tempo.");
      return;
    }

    setIsSubmitting(true);
    try {
      const payload = {
        invoice_number: formValues.invoice_number,
        vendor_name: formValues.vendor_name,
        amount: parseFloat(formValues.amount),
        received_date: formValues.received_date,
        due_date: calculatedDueDate,
        receipt_image: formValues.receipt_image,
        notes: formValues.notes,
      };

      await createPOBill(payload);
      toast.success("Tagihan PO berhasil ditambahkan!");
      setIsCreateOpen(false);
      // Reset form
      setFormValues({
        invoice_number: "",
        vendor_name: "",
        amount: "",
        received_date: new Date().toISOString().split("T")[0],
        due_date_type: "terms",
        payment_terms: "30",
        custom_terms_days: "",
        custom_due_date: "",
        receipt_image: "",
        notes: "",
      });
      fetchBills();
    } catch (err) {
      console.error(err);
      toast.error(err.response?.data?.error || "Gagal menyimpan tagihan PO");
    } finally {
      setIsSubmitting(false);
    }
  };

  const handleMarkAsPaid = async (id) => {
    try {
      await markAsPaid(id);
      toast.success("Tagihan PO berhasil ditandai LUNAS!");
      fetchBills();
    } catch (err) {
      console.error(err);
      toast.error("Gagal menandai lunas");
    }
  };

  const handleDeleteConfirm = async () => {
    if (!billToDelete) return;
    try {
      await deletePOBill(billToDelete.id);
      toast.success("Tagihan PO berhasil dihapus");
      setIsDeleteOpen(false);
      setBillToDelete(null);
      fetchBills();
    } catch (err) {
      console.error(err);
      toast.error("Gagal menghapus tagihan PO");
    }
  };

  // Date Logic for Countdown badges
  const getCountdownInfo = (dueDateStr) => {
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const dueDate = new Date(dueDateStr);
    dueDate.setHours(0, 0, 0, 0);

    const diffTime = dueDate.getTime() - today.getTime();
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));

    if (diffDays < 0) {
      return {
        label: `Terlambat ${Math.abs(diffDays)} hari`,
        colorClass: "bg-red-50 text-red-700 border border-red-200",
        isUrgent: true,
      };
    } else if (diffDays === 0) {
      return {
        label: "JATUH TEMPO HARI INI",
        colorClass: "bg-amber-100 text-amber-900 border border-amber-300 animate-pulse font-black",
        isUrgent: true,
      };
    } else if (diffDays === 1) {
      return {
        label: "Jatuh tempo besok",
        colorClass: "bg-amber-50 text-amber-800 border border-amber-200 font-bold",
        isUrgent: true,
      };
    } else if (diffDays <= 7) {
      return {
        label: `Sisa ${diffDays} hari`,
        colorClass: "bg-orange-50 text-orange-700 border border-orange-200 font-medium",
        isUrgent: false,
      };
    } else {
      return {
        label: `Sisa ${diffDays} hari`,
        colorClass: "bg-emerald-50 text-emerald-700 border border-emerald-200 font-medium",
        isUrgent: false,
      };
    }
  };

  // Filter & Sort Bills
  const filteredBills = bills
    .filter((bill) => {
      const matchStatus = bill.status === activeTab;
      const matchSearch =
        bill.vendor_name.toLowerCase().includes(searchTerm.toLowerCase()) ||
        bill.invoice_number.toLowerCase().includes(searchTerm.toLowerCase()) ||
        (bill.notes && bill.notes.toLowerCase().includes(searchTerm.toLowerCase()));
      return matchStatus && matchSearch;
    })
    .sort((a, b) => {
      if (sortBy === "due_date_asc") {
        return new Date(a.due_date) - new Date(b.due_date);
      } else if (sortBy === "due_date_desc") {
        return new Date(b.due_date) - new Date(a.due_date);
      } else if (sortBy === "received_date_desc") {
        return new Date(b.received_date) - new Date(a.received_date);
      } else if (sortBy === "amount_desc") {
        return b.amount - a.amount;
      } else if (sortBy === "amount_asc") {
        return a.amount - b.amount;
      }
      return 0;
    });

  // Calculate Statistics
  const unpaidBills = bills.filter((b) => b.status === "pending");
  const paidBills = bills.filter((b) => b.status === "paid");

  const totalOutstanding = unpaidBills.reduce((sum, b) => sum + b.amount, 0);

  const overdueCount = unpaidBills.filter((b) => {
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    return new Date(b.due_date) < today;
  }).length;

  const dueSoonCount = unpaidBills.filter((b) => {
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const due = new Date(b.due_date);
    const diffTime = due.getTime() - today.getTime();
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
    return diffDays >= 0 && diffDays <= 7;
  }).length;

  const formatDate = (dateStr) => {
    if (!dateStr) return "-";
    const date = new Date(dateStr);
    return date.toLocaleDateString("id-ID", {
      day: "2-digit",
      month: "short",
      year: "numeric",
    });
  };

  if (loading && bills.length === 0) {
    return (
      <div className="p-4 sm:p-6 lg:p-8 space-y-6">
        <div className="flex flex-col gap-2">
          <Skeleton variant="text" width={280} height={40} />
          <Skeleton variant="text" width={380} height={20} />
        </div>
        <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
          <Skeleton variant="rounded" height={110} className="rounded-lg" />
          <Skeleton variant="rounded" height={110} className="rounded-lg" />
          <Skeleton variant="rounded" height={110} className="rounded-lg" />
        </div>
        <Skeleton variant="rounded" height={400} className="rounded-lg" />
      </div>
    );
  }

  return (
    <div className="p-4 sm:p-6 lg:p-8 max-w-7xl mx-auto space-y-6">
      {/* Header */}
      <div className="flex flex-col md:flex-row md:items-end md:justify-between gap-4">
        <div>
          <div className="flex items-center gap-3 mb-1">
            <div className="p-2 rounded-lg bg-red-50 border border-red-100 text-red-600">
              <CalendarClock className="w-6 h-6" />
            </div>
            <h1 className="text-2xl font-bold text-gray-900 tracking-tight">
              Tagihan PO
            </h1>
          </div>
          <p className="text-sm text-gray-500">
            Kelola pembayaran produk Purchase Order, pantau sisa hari jatuh tempo, dan simpan nota penerimaan.
          </p>
        </div>

        <div className="flex items-center gap-3">
          <Button
            variant="primary"
            size="md"
            icon={Plus}
            onClick={() => setIsCreateOpen(true)}
          >
            Tambah Tagihan Baru
          </Button>
        </div>
      </div>

      {/* Summary Statistics */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
        <StatCard
          label="Total Belum Dibayar"
          value={formatCurrency(totalOutstanding)}
          icon={TrendingUp}
          colorClass="text-red-600"
        />
        <StatCard
          label="Terlambat (Overdue)"
          value={`${overdueCount} Tagihan`}
          icon={AlertCircle}
          colorClass="text-red-600"
        />
        <StatCard
          label="Jatuh Tempo 7 Hari Ke Depan"
          value={`${dueSoonCount} Tagihan`}
          icon={Clock}
          colorClass="text-amber-600"
        />
      </div>

      {/* Main Card View */}
      <Card>
        {/* Toolbar & Filters */}
        <div className="flex flex-col lg:flex-row gap-4 items-center justify-between pb-4 mb-4 border-b border-gray-100">
          {/* Tabs */}
          <div className="flex bg-gray-100 p-1 rounded-lg border border-gray-200 w-full lg:w-auto">
            <button
              onClick={() => setActiveTab("pending")}
              className={`flex-1 lg:flex-initial flex items-center justify-center gap-2 px-5 py-2 rounded-md text-xs font-semibold uppercase tracking-wider transition-all ${
                activeTab === "pending"
                  ? "bg-red-600 text-white shadow-sm font-bold"
                  : "text-gray-600 hover:text-gray-900"
              }`}
            >
              <Clock className="w-4 h-4" />
              Belum Lunas ({unpaidBills.length})
            </button>
            <button
              onClick={() => setActiveTab("paid")}
              className={`flex-1 lg:flex-initial flex items-center justify-center gap-2 px-5 py-2 rounded-md text-xs font-semibold uppercase tracking-wider transition-all ${
                activeTab === "paid"
                  ? "bg-emerald-600 text-white shadow-sm font-bold"
                  : "text-gray-600 hover:text-gray-900"
              }`}
            >
              <CheckCircle2 className="w-4 h-4" />
              Lunas ({paidBills.length})
            </button>
          </div>

          {/* Search and Sort */}
          <div className="flex flex-col sm:flex-row gap-3 w-full lg:w-auto items-stretch">
            {/* Search Input */}
            <div className="relative flex-1 sm:w-64">
              <span className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                <Search className="h-4 w-4 text-gray-400" />
              </span>
              <input
                type="text"
                placeholder="Cari vendor, invoice..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                className="w-full pl-9 pr-4 py-2 rounded-lg bg-white border border-gray-200 text-sm text-gray-900 placeholder-gray-400 focus:outline-none focus:border-red-500 focus:ring-1 focus:ring-red-500 transition-all"
              />
            </div>

            {/* Sort Select */}
            <select
              value={sortBy}
              onChange={(e) => setSortBy(e.target.value)}
              className="bg-white border border-gray-200 text-gray-700 text-sm py-2 px-3 rounded-lg focus:outline-none focus:border-red-500 transition-all font-medium"
            >
              <option value="due_date_asc">Tempo Terdekat</option>
              <option value="due_date_desc">Tempo Terjauh</option>
              <option value="received_date_desc">Tanggal Terima (Baru)</option>
              <option value="amount_desc">Tagihan Terbesar</option>
              <option value="amount_asc">Tagihan Terkecil</option>
            </select>
          </div>
        </div>

        {/* Table / List Container */}
        {filteredBills.length === 0 ? (
          <div className="flex flex-col items-center justify-center py-16 text-gray-500 space-y-3">
            <div className="p-4 rounded-full bg-gray-50 border border-gray-200">
              <FileText className="w-10 h-10 text-gray-400" />
            </div>
            <div className="text-center">
              <p className="text-base font-semibold text-gray-800">Tidak ada data tagihan</p>
              <p className="text-xs text-gray-500 mt-1">
                {searchTerm ? "Coba ganti kata kunci pencarian Anda." : "Klik tombol 'Tambah Tagihan Baru' untuk mulai."}
              </p>
            </div>
          </div>
        ) : (
          <div className="overflow-x-auto -mx-4 sm:-mx-6">
            <table className="w-full border-collapse text-left">
              <thead>
                <tr className="bg-gray-50 border-b border-gray-200 text-gray-600 text-xs font-semibold uppercase tracking-wider">
                  <th className="py-3 pl-6">Vendor & Invoice</th>
                  <th className="py-3 px-4">Nominal</th>
                  <th className="py-3 px-4">Tanggal Terima</th>
                  <th className="py-3 px-4">Batas Pembayaran</th>
                  <th className="py-3 px-4 text-center">Nota</th>
                  <th className="py-3 px-4">Countdown / Status</th>
                  <th className="py-3 pr-6 text-right">Aksi</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-100 text-sm text-gray-700">
                {filteredBills.map((bill) => {
                  const countdown = getCountdownInfo(bill.due_date);
                  return (
                    <tr key={bill.id} className="hover:bg-gray-50/80 transition-colors">
                      <td className="py-3 pl-6">
                        <div className="flex flex-col">
                          <span className="font-semibold text-gray-900 group-hover:text-red-600 transition-colors">
                            {bill.vendor_name}
                          </span>
                          <span className="text-xs text-gray-500 mt-0.5">
                            {bill.invoice_number}
                          </span>
                        </div>
                      </td>
                      <td className="py-3 px-4 font-bold text-gray-900">
                        {formatCurrency(bill.amount)}
                      </td>
                      <td className="py-3 px-4 text-gray-600">
                        {formatDate(bill.received_date)}
                      </td>
                      <td className="py-3 px-4 text-gray-600">
                        {formatDate(bill.due_date)}
                      </td>
                      <td className="py-3 px-4 text-center">
                        {bill.receipt_image ? (
                          <button
                            onClick={() => {
                              setSelectedReceiptUrl(bill.receipt_image);
                              setIsViewerOpen(true);
                            }}
                            className="p-1.5 rounded-lg bg-gray-100 border border-gray-200 hover:bg-red-50 hover:text-red-600 hover:border-red-200 text-gray-600 transition-colors"
                            title="Lihat Foto Nota"
                          >
                            <ImageIcon className="w-4 h-4" />
                          </button>
                        ) : (
                          <span className="text-gray-400 text-xs italic">Tidak ada</span>
                        )}
                      </td>
                      <td className="py-3 px-4">
                        {bill.status === "paid" ? (
                          <div className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-md bg-emerald-50 text-emerald-700 border border-emerald-200 text-xs font-semibold">
                            <Check className="w-3.5 h-3.5" />
                            Lunas ({formatDate(bill.paid_date)})
                          </div>
                        ) : (
                          <div className={`inline-flex items-center px-2.5 py-1 rounded-md text-xs font-semibold ${countdown.colorClass}`}>
                            {countdown.isUrgent && <AlertCircle className="w-3.5 h-3.5 mr-1 flex-shrink-0" />}
                            {countdown.label}
                          </div>
                        )}
                      </td>
                      <td className="py-3 pr-6 text-right">
                        <div className="flex items-center justify-end gap-2">
                          {bill.status === "pending" && (
                            <button
                              onClick={() => handleMarkAsPaid(bill.id)}
                              className="px-3 py-1.5 rounded-md bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-medium transition-colors shadow-sm"
                            >
                              Tandai Lunas
                            </button>
                          )}
                          <button
                            onClick={() => {
                              setBillToDelete(bill);
                              setIsDeleteOpen(true);
                            }}
                            className="p-1.5 rounded-md text-gray-400 hover:text-red-600 hover:bg-red-50 transition-colors"
                            title="Hapus Tagihan"
                          >
                            <Trash2 className="w-4 h-4" />
                          </button>
                        </div>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </Card>

      {/* CREATE MODAL */}
      <Modal
        isOpen={isCreateOpen}
        onClose={() => setIsCreateOpen(false)}
        title="Tambah Tagihan PO Baru"
        maxWidth="max-w-xl"
      >
        <form onSubmit={handleFormSubmit} className="space-y-6">
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <Input
              label="Nama Vendor / Supplier"
              name="vendor_name"
              placeholder="e.g. PT Sinar Abadi"
              value={formValues.vendor_name}
              onChange={handleInputChange}
              required
            />
            <Input
              label="Nomor Invoice / PO"
              name="invoice_number"
              placeholder="e.g. INV/2026/06/001"
              value={formValues.invoice_number}
              onChange={handleInputChange}
              required
            />
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            <Input
              label="Nominal Tagihan (Rupiah)"
              name="amount"
              type="number"
              placeholder="e.g. 5000000"
              value={formValues.amount}
              onChange={handleInputChange}
              required
            />
            <Input
              label="Tanggal Barang Diterima"
              name="received_date"
              type="date"
              value={formValues.received_date}
              onChange={handleInputChange}
              required
            />
          </div>

          {/* Payment Terms Calculator */}
          <div className="space-y-3 bg-gray-50 p-4 rounded-lg border border-gray-200">
            <label className="text-xs font-semibold text-gray-700 uppercase tracking-wider">
              Batas Jatuh Tempo Pembayaran
            </label>
            
            <div className="flex gap-4 mb-2">
              <label className="flex items-center gap-2 text-xs font-semibold text-gray-700 cursor-pointer">
                <input
                  type="radio"
                  name="due_date_type"
                  value="terms"
                  checked={formValues.due_date_type === "terms"}
                  onChange={handleInputChange}
                  className="text-red-600 focus:ring-red-500 border-gray-300"
                />
                Hitung dari Tenor (+Hari)
              </label>
              <label className="flex items-center gap-2 text-xs font-semibold text-gray-700 cursor-pointer">
                <input
                  type="radio"
                  name="due_date_type"
                  value="custom"
                  checked={formValues.due_date_type === "custom"}
                  onChange={handleInputChange}
                  className="text-red-600 focus:ring-red-500 border-gray-300"
                />
                Pilih Tanggal Manual
              </label>
            </div>

            {formValues.due_date_type === "terms" ? (
              <div className="space-y-3">
                <div className="flex flex-wrap gap-2">
                  {["30", "45", "60", "90"].map((days) => (
                    <button
                      key={days}
                      type="button"
                      onClick={() => setFormValues((prev) => ({ ...prev, payment_terms: days }))}
                      className={`px-3 py-1.5 rounded-md text-xs font-semibold border transition-all ${
                        formValues.payment_terms === days
                          ? "bg-red-600 text-white border-red-600 shadow-sm"
                          : "bg-white text-gray-700 border-gray-200 hover:border-gray-300"
                      }`}
                    >
                      +{days} Hari
                    </button>
                  ))}
                  <button
                    type="button"
                    onClick={() => setFormValues((prev) => ({ ...prev, payment_terms: "custom" }))}
                    className={`px-3 py-1.5 rounded-md text-xs font-semibold border transition-all ${
                      formValues.payment_terms === "custom"
                        ? "bg-red-600 text-white border-red-600 shadow-sm"
                        : "bg-white text-gray-700 border-gray-200 hover:border-gray-300"
                    }`}
                  >
                    Custom
                  </button>
                </div>

                {formValues.payment_terms === "custom" && (
                  <Input
                    label="Jumlah Hari Tenor"
                    name="custom_terms_days"
                    type="number"
                    placeholder="Contoh: 15, 50, 120"
                    value={formValues.custom_terms_days}
                    onChange={handleInputChange}
                    required
                  />
                )}
              </div>
            ) : (
              <Input
                label="Tanggal Jatuh Tempo"
                name="custom_due_date"
                type="date"
                value={formValues.custom_due_date}
                onChange={handleInputChange}
                required
              />
            )}

            {/* Live Calculated Due Date Output Preview */}
            <div className="pt-2 flex items-center justify-between text-xs border-t border-gray-200 font-medium">
              <span className="text-gray-500">Estimasi Jatuh Tempo:</span>
              <span className="text-red-600 text-sm font-bold flex items-center gap-1">
                <Calendar className="w-4 h-4" />
                {formatDate(getCalculatedDueDate()) || "Belum ditentukan"}
              </span>
            </div>
          </div>

          {/* Receipt Image Upload */}
          <div className="space-y-2">
            <label className="text-xs font-semibold text-gray-700 uppercase tracking-wider">
              Foto Nota / Tanda Terima (Opsional)
            </label>
            {formValues.receipt_image ? (
              <div className="relative group rounded-lg overflow-hidden border border-gray-200 aspect-video max-h-48">
                <img
                  src={`${BASE_URL || ""}${formValues.receipt_image}`}
                  alt="Receipt Preview"
                  className="w-full h-full object-cover"
                />
                <div className="absolute inset-0 bg-black/50 flex items-center justify-center opacity-0 group-hover:opacity-100 transition-opacity">
                  <button
                    type="button"
                    onClick={() => setFormValues((prev) => ({ ...prev, receipt_image: "" }))}
                    className="px-3 py-1.5 bg-red-600 hover:bg-red-700 text-white rounded-md text-xs font-semibold transition-colors"
                  >
                    Hapus
                  </button>
                </div>
              </div>
            ) : (
              <label className="flex flex-col items-center justify-center border-2 border-gray-300 border-dashed rounded-lg p-6 hover:bg-gray-50 hover:border-red-400 transition-all cursor-pointer">
                {isUploading ? (
                  <div className="flex flex-col items-center gap-2">
                    <RefreshCw className="w-6 h-6 text-red-600 animate-spin" />
                    <span className="text-xs font-semibold text-gray-500">Mengunggah file...</span>
                  </div>
                ) : (
                  <div className="flex flex-col items-center gap-1.5">
                    <Upload className="w-6 h-6 text-gray-400" />
                    <span className="text-xs font-semibold text-gray-700">Pilih berkas foto nota</span>
                    <span className="text-[10px] text-gray-400">JPEG, PNG, WEBP hingga 5MB</span>
                  </div>
                )}
                <input
                  type="file"
                  accept="image/*"
                  onChange={handleUploadImage}
                  className="hidden"
                  disabled={isUploading}
                />
              </label>
            )}
          </div>

          {/* Notes */}
          <div className="space-y-1">
            <label className="text-xs font-semibold text-gray-700 uppercase tracking-wider">
              Catatan Tambahan
            </label>
            <textarea
              name="notes"
              rows="3"
              placeholder="e.g. Produk PO Susu Bayi, bayar via transfer Mandiri"
              value={formValues.notes}
              onChange={handleInputChange}
              className="w-full px-3 py-2 rounded-lg bg-white border border-gray-300 text-sm text-gray-900 placeholder-gray-400 focus:outline-none focus:border-red-500 focus:ring-1 focus:ring-red-500 transition-all"
            />
          </div>

          <div className="flex gap-3 justify-end pt-4 border-t border-gray-100">
            <Button
              type="button"
              variant="secondary"
              onClick={() => setIsCreateOpen(false)}
              disabled={isSubmitting}
            >
              Batal
            </Button>
            <Button
              type="submit"
              variant="primary"
              disabled={isSubmitting || isUploading}
              className="px-5"
            >
              {isSubmitting ? "Menyimpan..." : "Simpan Tagihan"}
            </Button>
          </div>
        </form>
      </Modal>

      {/* LIGHTBOX VIEWER MODAL */}
      <Modal
        isOpen={isViewerOpen}
        onClose={() => setIsViewerOpen(false)}
        title="Foto Nota Penerimaan"
        maxWidth="max-w-3xl"
      >
        <div className="flex items-center justify-center p-2 bg-gray-50 rounded-lg border border-gray-200 overflow-hidden">
          <img
            src={`${BASE_URL || ""}${selectedReceiptUrl}`}
            alt="Nota Tagihan PO"
            className="max-h-[70vh] object-contain rounded"
          />
        </div>
        <div className="mt-4 flex justify-end">
          <Button variant="secondary" onClick={() => setIsViewerOpen(false)}>
            Tutup
          </Button>
        </div>
      </Modal>

      {/* DELETE CONFIRM DIALOG */}
      <ConfirmDialog
        isOpen={isDeleteOpen}
        onClose={() => setIsDeleteOpen(false)}
        onConfirm={handleDeleteConfirm}
        title="Hapus Tagihan PO?"
        message={`Apakah Anda yakin ingin menghapus tagihan PO dari ${billToDelete?.vendor_name || "vendor ini"}? Tindakan ini tidak dapat dibatalkan.`}
        confirmText="Hapus Tagihan"
        cancelText="Batal"
      />
    </div>
  );
}
