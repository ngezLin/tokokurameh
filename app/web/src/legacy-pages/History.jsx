import { useEffect, useState, useMemo } from "react";
import { formatCurrency } from "../utils/format";
import toast from "react-hot-toast";
import {
  getTransactionHistory,
  refundTransaction,
} from "../services/transactionService";
import ReceiptModal from "../components/transactions/ReceiptModal";
import ConfirmDialog from "../components/common/ConfirmDialog";
import StatusBadge from "../components/common/StatusBadge";
import {
  Calendar,
  Undo2,
  Eye,
  History as HistoryIcon,
  DollarSign,
  CheckCircle2,
} from "lucide-react";
import StatCard from "../components/common/StatCard";
import Card from "../components/common/Card";
import Button from "../components/common/Button";
import Pagination from "../components/common/Pagination";

// StatusBadge is now imported from shared components

export default function History() {
  const [transactions, setTransactions] = useState([]);
  const [selectedTransaction, setSelectedTransaction] = useState(null);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [filterDate, setFilterDate] = useState(() => {
    const today = new Date().toISOString().split("T")[0];
    return today;
  });

  const [currentPage, setCurrentPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [totalItems, setTotalItems] = useState(0);
  const itemsPerPage = 10;
  const [loading, setLoading] = useState(false);
  const [refundTarget, setRefundTarget] = useState(null);

  // Stats calculation
  const stats = useMemo(() => {
    const totalRevenue = transactions.reduce(
      (acc, curr) => acc + (curr.status === "completed" ? curr.total : 0),
      0,
    );
    const completedCount = transactions.filter(
      (t) => t.status === "completed",
    ).length;
    const refundedCount = transactions.filter(
      (t) => t.status === "refunded",
    ).length;

    return {
      revenue: totalRevenue,
      completed: completedCount,
      refunded: refundedCount,
    };
  }, [transactions]);

  const fetchHistory = async (page = 1, date = "") => {
    try {
      setLoading(true);
      const res = await getTransactionHistory(page, itemsPerPage, date);
      const sortedData = res.data.sort(
        (a, b) => new Date(b.created_at) - new Date(a.created_at),
      );
      setTransactions(sortedData);
      setTotalPages(res.totalPages || res.total_pages || 1);
      setTotalItems(res.total || 0);
      setCurrentPage(res.page || 1);
    } catch (err) {
      console.error("Failed to fetch history:", err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchHistory(currentPage, filterDate);
  }, [currentPage, filterDate]);

  const viewDetails = (trx) => {
    setSelectedTransaction(trx);
    setIsModalOpen(true);
  };

  const handleRefund = async (id) => {
    try {
      await refundTransaction(id);
      setRefundTarget(null);
      await fetchHistory(currentPage, filterDate);
      toast.success("Transaction refunded successfully");
    } catch (err) {
      console.error("Refund failed:", err);
      toast.error("Failed to refund transaction");
    }
  };

  const handleDateChange = (e) => {
    setFilterDate(e.target.value);
    setCurrentPage(1);
  };

  const clearFilter = () => {
    setFilterDate("");
    setCurrentPage(1);
  };

  const paymentBadgeClass = (paymentMethod) => {
    if (paymentMethod === "qris")
      return "bg-purple-50 text-purple-700 border-purple-200";
    if (paymentMethod === "transfer")
      return "bg-blue-50 text-blue-700 border-blue-200";
    if (paymentMethod === "kasbon")
      return "bg-amber-50 text-amber-800 border-amber-200";
    return "bg-slate-100 text-slate-700 border-slate-200";
  };

  return (
    <div className="mx-auto max-w-7xl space-y-6 p-4 sm:p-6 lg:p-8">
      <div className="flex flex-col justify-between gap-4 md:flex-row md:items-center">
        <div>
          <div className="mb-1 flex items-center gap-3">
            <div className="flex size-11 items-center justify-center rounded-xl bg-red-50 text-red-600 ring-1 ring-red-100">
              <HistoryIcon className="h-5 w-5" />
            </div>
            <h1 className="text-2xl font-extrabold tracking-tight text-slate-900">
              Transaction History
            </h1>
          </div>
          <p className="text-sm text-slate-500">
            Track and manage all your sales transactions.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-3">
          <div className="group relative">
            <div className="pointer-events-none absolute inset-y-0 left-0 flex items-center pl-3">
              <Calendar className="h-4 w-4 text-slate-400 transition-colors group-focus-within:text-red-600" />
            </div>
            <input
              type="date"
              value={filterDate}
              onChange={handleDateChange}
              className="rounded-xl border border-[#d8dee8] bg-white py-2 pl-9 pr-3 text-sm text-slate-800 outline-none transition-all focus:border-red-500 focus:ring-4 focus:ring-red-500/10"
            />
          </div>
          {filterDate && (
            <Button variant="ghost" onClick={clearFilter} className="h-9">
              All Time
            </Button>
          )}
        </div>
      </div>

      <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
        <StatCard
          label="This Page Revenue"
          value={formatCurrency(stats.revenue)}
          icon={DollarSign}
          colorClass="text-emerald-600"
        />
        <StatCard
          label="Completed"
          value={`${stats.completed} Trx`}
          icon={CheckCircle2}
          colorClass="text-blue-600"
        />
        <StatCard
          label="Refund"
          value={`${stats.refunded} Trx`}
          icon={Undo2}
          colorClass="text-red-600"
        />
      </div>

      {loading ? (
        <div className="flex flex-col items-center justify-center rounded-2xl border border-[#e8ecf2] bg-white py-20">
          <div className="h-8 w-8 animate-spin rounded-full border-[3px] border-red-600 border-t-transparent"></div>
          <p className="mt-3 text-sm text-slate-500">
            Loading transaction data...
          </p>
        </div>
      ) : (
        <Card bodyClassName="p-0">
          {/* Desktop Table View */}
          <div className="hidden overflow-x-auto md:block">
            <table className="w-full text-left">
              <thead>
                <tr className="border-b border-[#eef1f6] bg-slate-50/80 text-[11px] font-bold uppercase tracking-wider text-slate-500">
                  <th className="px-6 py-3.5">ID</th>
                  <th className="px-6 py-3.5">Status</th>
                  <th className="px-6 py-3.5">Payment</th>
                  <th className="px-6 py-3.5">Total</th>
                  <th className="px-6 py-3.5">Time</th>
                  <th className="px-6 py-3.5 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#f1f4f9] text-sm text-slate-700">
                {transactions.map((trx) => {
                  const dateObj =
                    typeof trx.created_at === "number"
                      ? new Date(trx.created_at * 1000)
                      : new Date(trx.created_at);
                  const formattedDate = isNaN(dateObj.getTime())
                    ? "-"
                    : dateObj.toLocaleString("en-US", {
                        day: "2-digit",
                        month: "short",
                        year: "numeric",
                        hour: "2-digit",
                        minute: "2-digit",
                      });
                  const paymentMethod = (trx.payment_type || "cash").toLowerCase();
                  return (
                    <tr
                      key={trx.id}
                      className="group transition-colors hover:bg-slate-50/70"
                    >
                      <td className="px-6 py-3.5 font-mono text-xs text-slate-500 transition-colors group-hover:text-red-600">
                        #{trx.id}
                      </td>
                      <td className="px-6 py-3.5">
                        <StatusBadge status={trx.status} />
                      </td>
                      <td className="px-6 py-3.5">
                        <span
                          className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-[11px] font-semibold uppercase ${paymentBadgeClass(
                            paymentMethod,
                          )}`}
                        >
                          {paymentMethod}
                        </span>
                      </td>
                      <td className="px-6 py-3.5">
                        <span className="font-bold text-slate-900">
                          Rp {trx.total?.toLocaleString() || 0}
                        </span>
                      </td>
                      <td className="px-6 py-3.5 text-sm text-slate-600">
                        {formattedDate}
                      </td>
                      <td className="px-6 py-3.5 text-right">
                        <div className="flex items-center justify-end gap-1.5">
                          <button
                            title="Details"
                            className="rounded-lg bg-slate-100 p-1.5 text-slate-600 transition-colors hover:bg-red-50 hover:text-red-600"
                            onClick={() => viewDetails(trx)}
                          >
                            <Eye className="h-4 w-4" />
                          </button>
                          {trx.status === "completed" && (
                            <button
                              title="Refund"
                              className="rounded-lg bg-red-50 p-1.5 text-red-600 transition-colors hover:bg-red-100"
                              onClick={() => setRefundTarget(trx.id)}
                            >
                              <Undo2 className="h-4 w-4" />
                            </button>
                          )}
                        </div>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>

          {/* Mobile Card View */}
          <div className="md:hidden">
            <div className="divide-y divide-[#f1f4f9]">
              {transactions.map((trx) => {
                const dateObj =
                  typeof trx.created_at === "number"
                    ? new Date(trx.created_at * 1000)
                    : new Date(trx.created_at);
                const formattedDate = isNaN(dateObj.getTime())
                  ? "-"
                  : dateObj.toLocaleString("en-US", {
                      day: "2-digit",
                      month: "short",
                      year: "numeric",
                      hour: "2-digit",
                      minute: "2-digit",
                    });
                const paymentMethod = (trx.payment_type || "cash").toLowerCase();
                return (
                  <div
                    key={trx.id}
                    className="p-4 transition-colors hover:bg-slate-50"
                  >
                    <div className="mb-2 flex items-start justify-between">
                      <div className="flex flex-col gap-1">
                        <span className="font-mono text-xs text-slate-500">
                          #{trx.id}
                        </span>
                        <div className="flex flex-wrap items-center gap-1.5">
                          <StatusBadge status={trx.status} />
                          <span
                            className={`inline-flex items-center rounded-full border px-1.5 py-0.5 text-[10px] font-semibold uppercase ${paymentBadgeClass(
                              paymentMethod,
                            )}`}
                          >
                            {paymentMethod}
                          </span>
                        </div>
                      </div>
                      <div className="text-right">
                        <div className="text-base font-bold text-slate-900">
                          Rp {trx.total?.toLocaleString() || 0}
                        </div>
                        <div className="text-xs text-slate-500">
                          {formattedDate}
                        </div>
                      </div>
                    </div>
                    <div className="mt-3 flex items-center gap-2">
                      <button
                        className="flex flex-1 items-center justify-center gap-1.5 rounded-lg bg-slate-100 px-3 py-1.5 text-xs font-semibold text-slate-700 transition-colors hover:bg-slate-200"
                        onClick={() => viewDetails(trx)}
                      >
                        <Eye className="h-4 w-4" />
                        Details
                      </button>
                      {trx.status === "completed" && (
                        <button
                          className="flex flex-1 items-center justify-center gap-1.5 rounded-lg bg-red-50 px-3 py-1.5 text-xs font-semibold text-red-600 transition-colors hover:bg-red-100"
                          onClick={() => setRefundTarget(trx.id)}
                        >
                          <Undo2 className="h-4 w-4" />
                          Refund
                        </button>
                      )}
                    </div>
                  </div>
                );
              })}
            </div>
          </div>

          {transactions.length === 0 && (
            <div className="py-16 text-center">
              <HistoryIcon className="mx-auto mb-3 h-10 w-10 text-slate-300" />
              <p className="text-sm text-slate-500">No transactions found</p>
            </div>
          )}

          {totalPages > 1 && (
            <div className="border-t border-[#eef1f6] bg-slate-50/60 px-6 py-3">
              <Pagination
                currentPage={currentPage}
                totalPages={totalPages}
                totalItems={totalItems}
                itemsPerPage={itemsPerPage}
                currentItemsCount={transactions.length}
                onNext={() => setCurrentPage((p) => Math.min(p + 1, totalPages))}
                onPrevious={() => setCurrentPage((p) => Math.max(p - 1, 1))}
                onPageChange={setCurrentPage}
              />
            </div>
          )}
        </Card>
      )}

      <ReceiptModal
        isOpen={isModalOpen}
        onClose={() => setIsModalOpen(false)}
        transaction={selectedTransaction}
      />

      <ConfirmDialog
        isOpen={!!refundTarget}
        onClose={() => setRefundTarget(null)}
        onConfirm={() => handleRefund(refundTarget)}
        title="Confirm Refund"
        message="Are you sure you want to refund this transaction? This action cannot be undone."
        confirmText="Yes, Refund"
        variant="danger"
      />
    </div>
  );
}
