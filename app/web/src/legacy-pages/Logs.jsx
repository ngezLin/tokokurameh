import { useEffect, useState, useCallback } from "react";
import { getInventoryHistory } from "../services/inventoryService";
import { getItemsPaginated } from "../services/transactionService";
import SearchableSelect from "../components/common/SearchableSelect";
import Pagination from "../components/common/Pagination";
import { Activity, Filter, RotateCcw } from "lucide-react";

const typeBadgeClass = (type) => {
  switch (type) {
    case "sale":
      return "bg-blue-50 text-blue-700 border-blue-200";
    case "restock":
      return "bg-emerald-50 text-emerald-700 border-emerald-200";
    case "adjustment":
      return "bg-purple-50 text-purple-700 border-purple-200";
    case "refund":
      return "bg-orange-50 text-orange-700 border-orange-200";
    default:
      return "bg-slate-100 text-slate-700 border-slate-200";
  }
};

export default function Logs() {
  const [logs, setLogs] = useState([]);
  const [loading, setLoading] = useState(false);

  // Filters
  const [startDate, setStartDate] = useState("");
  const [endDate, setEndDate] = useState("");
  const [selectedItem, setSelectedItem] = useState("");
  const [selectedItemLabel, setSelectedItemLabel] = useState("");
  const [type, setType] = useState("");
  const [items, setItems] = useState([]);

  // Item Pagination
  const [itemsPage, setItemsPage] = useState(1);
  const [hasMoreItems, setHasMoreItems] = useState(false);
  const [loadingMoreItems, setLoadingMoreItems] = useState(false);
  const [itemSearchTerm, setItemSearchTerm] = useState("");

  // Pagination for Logs
  const [currentPage, setCurrentPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [totalItems, setTotalItems] = useState(0);
  const itemsPerPage = 10;

  const fetchItems = useCallback(async (search = "", page = 1) => {
    try {
      if (page > 1) setLoadingMoreItems(true);

      const res = await getItemsPaginated({
        name: search,
        page: page,
        limit: 20,
      });

      if (page === 1) {
        setItems(res.data || []);
      } else {
        setItems((prev) => [...prev, ...(res.data || [])]);
      }

      setHasMoreItems(page < (res.meta?.totalPages || res.total_pages || 1));
      return res.data || [];
    } catch (err) {
      console.error("Failed to fetch items for filter", err);
      return [];
    } finally {
      setLoadingMoreItems(false);
    }
  }, []);

  useEffect(() => {
    const initData = async () => {
      const itemsList = await fetchItems();
      if (!selectedItem && itemsList.length > 0) {
        const firstItem = itemsList[0];
        setSelectedItem(firstItem.id);
        setSelectedItemLabel(firstItem.name);
      }
    };
    initData();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  const fetchHistory = useCallback(async () => {
    if (!selectedItem) {
      setLogs([]);
      setTotalPages(1);
      return;
    }
    setLoading(true);
    try {
      const filters = {
        item_id: selectedItem,
        start_date: startDate,
        end_date: endDate,
        type: type !== "all" ? type : "",
      };

      const res = await getInventoryHistory(currentPage, itemsPerPage, filters);

      setLogs(res.data || []);
      setTotalPages(res.total_pages || 1);
      setTotalItems(res.total || 0);
      setCurrentPage(res.page || 1);
    } catch (err) {
      console.error("Failed to fetch inventory history:", err);
    } finally {
      setLoading(false);
    }
  }, [currentPage, startDate, endDate, selectedItem, type]);

  useEffect(() => {
    fetchHistory();
  }, [fetchHistory]);

  const handleItemSearch = useCallback(
    (val) => {
      setItemSearchTerm(val);
      setItemsPage(1);
      fetchItems(val, 1);
    },
    [fetchItems],
  );

  const handleLoadMoreItems = useCallback(() => {
    const nextPage = itemsPage + 1;
    setItemsPage(nextPage);
    fetchItems(itemSearchTerm, nextPage);
  }, [itemsPage, itemSearchTerm, fetchItems]);

  const handleClearFilters = () => {
    setStartDate("");
    setEndDate("");
    setSelectedItem("");
    setType("");
    setCurrentPage(1);
  };

  return (
    <div className="mx-auto max-w-7xl space-y-6 p-4 sm:p-6 lg:p-8">
      {/* Page header */}
      <div className="flex flex-col gap-1">
        <div className="mb-1 flex items-center gap-3">
          <div className="flex size-11 items-center justify-center rounded-xl bg-red-50 text-red-600 ring-1 ring-red-100">
            <Activity className="h-5 w-5" />
          </div>
          <h1 className="text-2xl font-extrabold tracking-tight text-slate-900">
            Store Stock Mutations
          </h1>
        </div>
        <p className="text-sm text-slate-500">
          Monitor stock inflows, outflows, and inventory adjustment history.
        </p>
      </div>

      <div className="space-y-6">
        {/* Filters */}
        <div className="relative z-30 rounded-2xl border border-[#e8ecf2] bg-white p-5 shadow-[0_1px_2px_rgba(15,23,42,0.04),0_16px_34px_-24px_rgba(15,23,42,0.18)]">
          <div className="mb-4 flex items-center gap-2 text-[11px] font-bold uppercase tracking-[0.12em] text-slate-500">
            <Filter className="h-3.5 w-3.5" />
            Filter Data
          </div>
          <div className="grid grid-cols-1 items-end gap-4 md:grid-cols-5">
            <div>
              <label className="mb-1.5 block text-xs font-semibold text-slate-600">
                Product / Item
              </label>
              <SearchableSelect
                options={items}
                value={Number(selectedItem)}
                onChange={(val) => {
                  setSelectedItem(val);
                  const item = items.find((i) => i.id === val);
                  if (item) setSelectedItemLabel(item.name);
                  setCurrentPage(1);
                }}
                onSearch={handleItemSearch}
                selectedLabel={selectedItemLabel}
                placeholder="Select Product"
                className="w-full"
                onLoadMore={handleLoadMoreItems}
                hasMore={hasMoreItems}
                loadingMore={loadingMoreItems}
              />
            </div>

            <div>
              <label className="mb-1.5 block text-xs font-semibold text-slate-600">
                Mutation Type
              </label>
              <select
                className="w-full rounded-xl border border-[#d8dee8] bg-white px-3 py-2 text-sm text-slate-900 transition-all focus:border-red-500 focus:outline-none focus:ring-4 focus:ring-red-500/10"
                value={type}
                onChange={(e) => {
                  setType(e.target.value);
                  setCurrentPage(1);
                }}
              >
                <option value="">All Types</option>
                <option value="sale">Sale</option>
                <option value="restock">Restock</option>
                <option value="adjustment">Adjustment (Manual)</option>
                <option value="refund">Refund</option>
              </select>
            </div>

            <div>
              <label className="mb-1.5 block text-xs font-semibold text-slate-600">
                Start Date
              </label>
              <input
                type="date"
                className="w-full rounded-xl border border-[#d8dee8] bg-white px-3 py-2 text-sm text-slate-900 transition-all focus:border-red-500 focus:outline-none focus:ring-4 focus:ring-red-500/10"
                value={startDate}
                onChange={(e) => setStartDate(e.target.value)}
              />
            </div>

            <div>
              <label className="mb-1.5 block text-xs font-semibold text-slate-600">
                End Date
              </label>
              <input
                type="date"
                className="w-full rounded-xl border border-[#d8dee8] bg-white px-3 py-2 text-sm text-slate-900 transition-all focus:border-red-500 focus:outline-none focus:ring-4 focus:ring-red-500/10"
                value={endDate}
                onChange={(e) => setEndDate(e.target.value)}
              />
            </div>

            <div>
              <button
                onClick={handleClearFilters}
                className="inline-flex w-full items-center justify-center gap-2 rounded-xl border border-[#dfe4ec] bg-white px-4 py-2 text-sm font-semibold text-slate-700 shadow-sm transition-colors hover:bg-slate-50"
              >
                <RotateCcw className="h-4 w-4" />
                Reset Filter
              </button>
            </div>
          </div>
        </div>

        {/* Table */}
        <div className="overflow-hidden rounded-2xl border border-[#e8ecf2] bg-white shadow-[0_1px_2px_rgba(15,23,42,0.04),0_16px_34px_-24px_rgba(15,23,42,0.18)]">
          <div className="overflow-x-auto">
            <table className="min-w-full divide-y divide-[#f1f4f9]">
              <thead className="bg-slate-50/80">
                <tr className="text-[11px] font-bold uppercase tracking-wider text-slate-500">
                  <th className="px-6 py-3.5 text-left">Time</th>
                  <th className="px-6 py-3.5 text-left">Product Name</th>
                  <th className="px-6 py-3.5 text-left">Type</th>
                  <th className="px-6 py-3.5 text-left">Change Amount</th>
                  <th className="px-6 py-3.5 text-left">Final Stock</th>
                  <th className="px-6 py-3.5 text-left">Reference ID</th>
                  <th className="px-6 py-3.5 text-left">Note</th>
                  <th className="px-6 py-3.5 text-left">User</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-[#f1f4f9] text-sm">
                {loading ? (
                  <tr>
                    <td
                      colSpan="8"
                      className="px-6 py-12 text-center text-slate-500"
                    >
                      <div className="flex flex-col items-center justify-center gap-3">
                        <div className="h-7 w-7 animate-spin rounded-full border-[3px] border-red-600 border-t-transparent" />
                        <span className="text-sm">Loading data...</span>
                      </div>
                    </td>
                  </tr>
                ) : !selectedItem ? (
                  <tr>
                    <td
                      colSpan="8"
                      className="px-6 py-12 text-center text-sm text-slate-500"
                    >
                      Please select a product first to view stock mutations.
                    </td>
                  </tr>
                ) : logs.length === 0 ? (
                  <tr>
                    <td
                      colSpan="8"
                      className="px-6 py-12 text-center text-sm text-slate-500"
                    >
                      No stock mutation logs found for this product.
                    </td>
                  </tr>
                ) : (
                  logs.map((log) => (
                    <tr
                      key={log.id}
                      className="transition-colors hover:bg-slate-50/70"
                    >
                      <td className="whitespace-nowrap px-6 py-3.5 text-sm text-slate-600">
                        {new Date(log.created_at).toLocaleString("id-ID")}
                      </td>
                      <td className="whitespace-nowrap px-6 py-3.5 text-sm font-semibold text-slate-900">
                        {log.item?.name || "-"}
                      </td>
                      <td className="whitespace-nowrap px-6 py-3.5 text-sm">
                        <span
                          className={`inline-flex items-center rounded-full border px-2.5 py-0.5 text-[11px] font-bold uppercase tracking-wide ${typeBadgeClass(
                            log.type,
                          )}`}
                        >
                          {log.type}
                        </span>
                      </td>
                      <td
                        className={`whitespace-nowrap px-6 py-3.5 text-sm font-bold tabular-nums ${
                          log.change > 0 ? "text-emerald-600" : "text-red-600"
                        }`}
                      >
                        {log.change > 0 ? `+${log.change}` : log.change}
                      </td>
                      <td className="whitespace-nowrap px-6 py-3.5 font-mono text-sm font-medium text-slate-900">
                        {log.final_stock}
                      </td>
                      <td className="whitespace-nowrap px-6 py-3.5 font-mono text-sm text-slate-500">
                        {log.reference_id || "-"}
                      </td>
                      <td className="max-w-xs truncate px-6 py-3.5 text-sm text-slate-600">
                        {log.note || "-"}
                      </td>
                      <td className="whitespace-nowrap px-6 py-3.5 text-sm text-slate-500">
                        {log.user ? log.user.username : "-"}
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        </div>

        {/* Pagination */}
        {totalPages > 1 && (
          <Pagination
            currentPage={currentPage}
            totalPages={totalPages}
            totalItems={totalItems}
            itemsPerPage={itemsPerPage}
            currentItemsCount={logs.length}
            onNext={() => setCurrentPage((p) => Math.min(p + 1, totalPages))}
            onPrevious={() => setCurrentPage((p) => Math.max(p - 1, 1))}
            onPageChange={setCurrentPage}
          />
        )}
      </div>
    </div>
  );
}
