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

  return (
    <div className="p-4 sm:p-6 lg:p-8 max-w-7xl mx-auto space-y-6">
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
          <div className="flex items-center gap-3 mb-1">
            <div className="p-2 rounded-lg bg-red-50 border border-red-100 text-red-600">
              <HistoryIcon className="w-6 h-6" />
            </div>
            <h1 className="text-2xl font-bold text-gray-900 tracking-tight">
              Transaction History
            </h1>
          </div>
          <p className="text-sm text-gray-500">
            Track and manage all your sales transactions.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-3">
          <div className="relative group">
            <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
              <Calendar className="w-4 h-4 text-gray-400 group-focus-within:text-red-600 transition-colors" />
            </div>
            <input
              type="date"
              value={filterDate}
              onChange={handleDateChange}
              className="bg-white border border-gray-300 text-gray-800 pl-9 pr-3 py-2 rounded-lg text-sm outline-none focus:ring-1 focus:ring-red-500 focus:border-red-500 transition-all"
            />
          </div>
          {filterDate && (
            <Button variant="ghost" onClick={clearFilter} className="h-9">
              All Time
            </Button>
          )}
        </div>
      </div>

      <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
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
        <div className="flex flex-col items-center justify-center py-20 bg-white rounded-lg border border-gray-200">
          <div className="w-8 h-8 border-3 border-red-600 border-t-transparent rounded-full animate-spin"></div>
          <p className="text-gray-500 mt-3 text-sm">
            Loading transaction data...
          </p>
        </div>
      ) : (
        <Card className="p-0 overflow-hidden">
          {/* Desktop Table View */}
          <div className="hidden md:block overflow-x-auto">
            <table className="w-full text-left">
              <thead>
                <tr className="bg-gray-50 text-gray-600 border-b border-gray-200">
                  <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                    ID
                  </th>
                  <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                    Status
                  </th>
                  <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                    Payment
                  </th>
                  <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                    Total
                  </th>
                  <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider">
                    Time
                  </th>
                  <th className="px-6 py-3 text-xs font-semibold uppercase tracking-wider text-right">
                    Actions
                  </th>
                </tr>
              </thead>
              <tbody className="divide-y divide-gray-100 text-sm text-gray-700">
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
                      className="hover:bg-gray-50/80 transition-colors group"
                    >
                      <td className="px-6 py-3 font-mono text-xs text-gray-500 group-hover:text-red-600 transition-colors">
                        #{trx.id}
                      </td>
                      <td className="px-6 py-3">
                        <StatusBadge status={trx.status} />
                      </td>
                      <td className="px-6 py-3">
                        <span
                          className={`inline-flex items-center px-2 py-0.5 rounded text-xs font-semibold uppercase border ${
                            paymentMethod === "qris"
                              ? "bg-purple-50 text-purple-700 border-purple-200"
                              : paymentMethod === "transfer"
                              ? "bg-blue-50 text-blue-700 border-blue-200"
                              : paymentMethod === "kasbon"
                              ? "bg-amber-50 text-amber-800 border-amber-200"
                              : "bg-gray-100 text-gray-700 border-gray-200"
                          }`}
                        >
                          {paymentMethod}
                        </span>
                      </td>
                      <td className="px-6 py-3">
                        <span className="font-bold text-gray-900">
                          Rp {trx.total?.toLocaleString() || 0}
                        </span>
                      </td>
                      <td className="px-6 py-3 text-sm text-gray-600">
                        {formattedDate}
                      </td>
                      <td className="px-6 py-3 text-right">
                        <div className="flex items-center justify-end gap-1.5">
                          <button
                            title="Details"
                            className="p-1.5 bg-gray-100 hover:bg-red-50 text-gray-600 hover:text-red-600 rounded-md transition-colors"
                            onClick={() => viewDetails(trx)}
                          >
                            <Eye className="w-4 h-4" />
                          </button>
                          {trx.status === "completed" && (
                            <button
                              title="Refund"
                              className="p-1.5 bg-red-50 hover:bg-red-100 text-red-600 rounded-md transition-colors"
                              onClick={() => setRefundTarget(trx.id)}
                            >
                              <Undo2 className="w-4 h-4" />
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
            <div className="divide-y divide-gray-100">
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
                    className="p-4 hover:bg-gray-50 transition-colors"
                  >
                    <div className="flex justify-between items-start mb-2">
                      <div className="flex flex-col gap-1">
                        <span className="font-mono text-xs text-gray-500">
                          #{trx.id}
                        </span>
                        <div className="flex items-center gap-1.5 flex-wrap">
                          <StatusBadge status={trx.status} />
                          <span
                            className={`inline-flex items-center px-1.5 py-0.5 rounded text-[10px] font-semibold uppercase border ${
                              paymentMethod === "qris"
                                ? "bg-purple-50 text-purple-700 border-purple-200"
                                : paymentMethod === "transfer"
                                ? "bg-blue-50 text-blue-700 border-blue-200"
                                : paymentMethod === "kasbon"
                                ? "bg-amber-50 text-amber-800 border-amber-200"
                                : "bg-gray-100 text-gray-700 border-gray-200"
                            }`}
                          >
                            {paymentMethod}
                          </span>
                        </div>
                      </div>
                      <div className="text-right">
                        <div className="font-bold text-gray-900 text-base">
                          Rp {trx.total?.toLocaleString() || 0}
                        </div>
                        <div className="text-xs text-gray-500">
                          {formattedDate}
                        </div>
                      </div>
                    </div>
                    <div className="flex items-center gap-2 mt-3">
                      <button
                        className="flex-1 py-1.5 px-3 bg-gray-100 text-gray-700 hover:bg-gray-200 rounded-md transition-colors flex items-center justify-center gap-1.5 text-xs font-semibold"
                        onClick={() => viewDetails(trx)}
                      >
                        <Eye className="w-4 h-4" />
                        Details
                      </button>
                      {trx.status === "completed" && (
                        <button
                          className="flex-1 py-1.5 px-3 bg-red-50 text-red-600 hover:bg-red-100 rounded-md transition-colors flex items-center justify-center gap-1.5 text-xs font-semibold"
                          onClick={() => setRefundTarget(trx.id)}
                        >
                          <Undo2 className="w-4 h-4" />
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
              <HistoryIcon className="w-10 h-10 text-gray-300 mx-auto mb-3" />
              <p className="text-gray-500 text-sm">
                No transactions found
              </p>
            </div>
          )}

          {totalPages > 1 && (
            <div className="px-6 py-3 bg-gray-50 border-t border-gray-200">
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
