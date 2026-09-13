import { useEffect, useState, useCallback } from "react";
import { getInventoryHistory } from "../services/inventoryService";
import { getItemsPaginated } from "../services/transactionService";
import SearchableSelect from "../components/common/SearchableSelect";
import Pagination from "../components/common/Pagination";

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
    <div className="p-4 sm:p-6 lg:p-8 max-w-7xl mx-auto space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-gray-900 tracking-tight mb-1">
          Mutasi Stok Toko
        </h1>
        <p className="text-sm text-gray-500">
          Pantau riwayat mutasi masuk, keluar, dan penyesuaian stok barang.
        </p>
      </div>

      <div className="space-y-6">
        {/* Filters */}
        <div className="relative z-30 bg-white p-5 rounded-lg shadow-sm grid grid-cols-1 md:grid-cols-5 gap-4 items-end border border-gray-200">
          <div>
            <label className="block text-xs font-semibold text-gray-700 uppercase tracking-wider mb-1.5">
              Item / Barang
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
              placeholder="Pilih Item"
              className="w-full"
              onLoadMore={handleLoadMoreItems}
              hasMore={hasMoreItems}
              loadingMore={loadingMoreItems}
            />
          </div>

          <div>
            <label className="block text-xs font-semibold text-gray-700 uppercase tracking-wider mb-1.5">
              Tipe Mutasi
            </label>
            <select
              className="w-full bg-white border border-gray-300 rounded-lg px-3 py-2 text-sm text-gray-900 focus:outline-none focus:border-red-500 focus:ring-1 focus:ring-red-500 transition-all"
              value={type}
              onChange={(e) => {
                setType(e.target.value);
                setCurrentPage(1);
              }}
            >
              <option value="">Semua Tipe</option>
              <option value="sale">Penjualan</option>
              <option value="restock">Restock</option>
              <option value="adjustment">Penyesuaian (Manual)</option>
              <option value="refund">Refund</option>
            </select>
          </div>

          <div>
            <label className="block text-xs font-semibold text-gray-700 uppercase tracking-wider mb-1.5">
              Tanggal Mulai
            </label>
            <input
              type="date"
              className="w-full bg-white border border-gray-300 rounded-lg px-3 py-1.5 text-sm text-gray-900 focus:outline-none focus:border-red-500 focus:ring-1 focus:ring-red-500 transition-all"
              value={startDate}
              onChange={(e) => setStartDate(e.target.value)}
            />
          </div>

          <div>
            <label className="block text-xs font-semibold text-gray-700 uppercase tracking-wider mb-1.5">
              Tanggal Akhir
            </label>
            <input
              type="date"
              className="w-full bg-white border border-gray-300 rounded-lg px-3 py-1.5 text-sm text-gray-900 focus:outline-none focus:border-red-500 focus:ring-1 focus:ring-red-500 transition-all"
              value={endDate}
              onChange={(e) => setEndDate(e.target.value)}
            />
          </div>

          <div>
            <button
              onClick={handleClearFilters}
              className="w-full bg-gray-100 border border-gray-300 hover:bg-gray-200 text-gray-700 font-semibold py-2 px-4 rounded-lg text-sm transition-colors"
            >
              Reset Filter
            </button>
          </div>
        </div>

        {/* Table */}
        <div className="bg-white rounded-lg shadow-sm border border-gray-200 overflow-x-auto">
          <table className="min-w-full divide-y divide-gray-100">
            <thead className="bg-gray-50 border-b border-gray-200">
              <tr>
                <th className="px-6 py-3 text-left text-xs font-semibold text-gray-600 uppercase tracking-wider">
                  Waktu
                </th>
                <th className="px-6 py-3 text-left text-xs font-semibold text-gray-600 uppercase tracking-wider">
                  Nama Barang
                </th>
                <th className="px-6 py-3 text-left text-xs font-semibold text-gray-600 uppercase tracking-wider">
                  Tipe
                </th>
                <th className="px-6 py-3 text-left text-xs font-semibold text-gray-600 uppercase tracking-wider">
                  Jumlah Mutasi
                </th>
                <th className="px-6 py-3 text-left text-xs font-semibold text-gray-600 uppercase tracking-wider">
                  Stok Akhir
                </th>
                <th className="px-6 py-3 text-left text-xs font-semibold text-gray-600 uppercase tracking-wider">
                  Referensi ID
                </th>
                <th className="px-6 py-3 text-left text-xs font-semibold text-gray-600 uppercase tracking-wider">
                  Catatan
                </th>
                <th className="px-6 py-3 text-left text-xs font-semibold text-gray-600 uppercase tracking-wider">
                  User
                </th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-100 text-sm">
              {loading ? (
                <tr>
                  <td colSpan="8" className="px-6 py-12 text-center text-gray-500 italic">
                    Memuat data...
                  </td>
                </tr>
              ) : !selectedItem ? (
                <tr>
                  <td colSpan="8" className="px-6 py-12 text-center text-gray-500 italic">
                    Harap pilih barang terlebih dahulu untuk melihat mutasi stok.
                  </td>
                </tr>
              ) : logs.length === 0 ? (
                <tr>
                  <td colSpan="8" className="px-6 py-12 text-center text-gray-500 italic">
                    Tidak ada log mutasi stok untuk barang ini.
                  </td>
                </tr>
              ) : (
                logs.map((log) => (
                  <tr key={log.id} className="hover:bg-gray-50/80 transition-colors">
                    <td className="px-6 py-3 whitespace-nowrap text-sm text-gray-600">
                      {new Date(log.created_at).toLocaleString("id-ID")}
                    </td>
                    <td className="px-6 py-3 whitespace-nowrap text-sm font-semibold text-gray-900">
                      {log.item?.name || "-"}
                    </td>
                    <td className="px-6 py-3 whitespace-nowrap text-sm">
                      <span
                        className={`px-2.5 py-0.5 rounded-full text-xs font-semibold uppercase tracking-wider border ${
                          log.type === "sale"
                            ? "bg-blue-50 text-blue-700 border-blue-200"
                            : log.type === "restock"
                              ? "bg-emerald-50 text-emerald-700 border-emerald-200"
                              : log.type === "adjustment"
                                ? "bg-purple-50 text-purple-700 border-purple-200"
                                : log.type === "refund"
                                  ? "bg-orange-50 text-orange-700 border-orange-200"
                                  : "bg-gray-100 text-gray-700 border-gray-200"
                        }`}
                      >
                        {log.type}
                      </span>
                    </td>
                    <td className={`px-6 py-3 whitespace-nowrap text-sm font-bold ${log.change > 0 ? "text-emerald-600" : "text-red-600"}`}>
                      {log.change > 0 ? `+${log.change}` : log.change}
                    </td>
                    <td className="px-6 py-3 whitespace-nowrap text-sm text-gray-900 font-mono">
                      {log.final_stock}
                    </td>
                    <td className="px-6 py-3 whitespace-nowrap text-sm text-gray-500 font-mono">
                      {log.reference_id || "-"}
                    </td>
                    <td className="px-6 py-3 text-sm text-gray-600 max-w-xs truncate">
                      {log.note || "-"}
                    </td>
                    <td className="px-6 py-3 whitespace-nowrap text-sm text-gray-500">
                      {log.user ? log.user.username : "-"}
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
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
