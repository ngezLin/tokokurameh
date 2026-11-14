import { useEffect, useState, useCallback } from "react";
import {
  getItems,
  searchItemsByName,
  createItem,
  updateItem,
  deleteItem,
  importItems,
  exportItemsCSV,
} from "../services/itemService";
import ItemForm from "../components/items/ItemForm";
import ItemTable from "../components/items/ItemTable";
import ImportModal from "../components/items/ImportModal";
import Pagination from "../components/common/Pagination";
import ConfirmDialog from "../components/common/ConfirmDialog";
import Button from "../components/common/Button";
import toast from "react-hot-toast";
import { Plus, FileUp, FileDown, Search, Package } from "lucide-react";

export default function Items() {
  const [items, setItems] = useState([]);
  const [isModalOpen, setIsModalOpen] = useState(false);
  const [isImportModalOpen, setIsImportModalOpen] = useState(false);
  const [selectedItem, setSelectedItem] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  const [searchQuery, setSearchQuery] = useState("");
  const [exporting, setExporting] = useState(false);
  const [deleteTarget, setDeleteTarget] = useState(null);

  // Backend pagination state
  const [currentPage, setCurrentPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [totalItems, setTotalItems] = useState(0);
  const itemsPerPage = 100;

  const fetchItems = useCallback(
    async (page = 1, search = "") => {
      setLoading(true);
      setError("");
      try {
        let response;
        if (search.trim()) {
          response = await searchItemsByName(search.trim(), page, itemsPerPage);
        } else {
          response = await getItems(page, itemsPerPage);
        }

        const { data, meta } = response;

        setItems(data || []);
        setCurrentPage(meta?.page ?? 1);
        setTotalPages(meta?.total_pages ?? meta?.totalPages ?? 1);
        setTotalItems(meta?.total_items ?? meta?.total ?? 0);
      } catch (err) {
        setError("Failed to load products");
        console.error(err);
        setItems([]);
      } finally {
        setLoading(false);
      }
    },
    [itemsPerPage],
  );

  useEffect(() => {
    fetchItems(currentPage, searchQuery);
  }, [currentPage, searchQuery, fetchItems]);

  const handleAdd = () => {
    setSelectedItem(null);
    setIsModalOpen(true);
  };

  const handleEdit = (item) => {
    setSelectedItem(item);
    setIsModalOpen(true);
  };

  const handleDelete = async (id) => {
    try {
      await deleteItem(id);
      setDeleteTarget(null);
      fetchItems(currentPage, searchQuery);
      toast.success("Product deleted successfully");
    } catch (err) {
      setError("Failed to delete product");
      console.error(err);
    }
  };

  const handleSubmit = async (formData) => {
    try {
      if (selectedItem) {
        await updateItem(selectedItem.id, formData);
      } else {
        await createItem(formData);
      }
      setIsModalOpen(false);
      fetchItems(currentPage, searchQuery);
    } catch (err) {
      setError("Failed to save product");
      console.error(err);
    }
  };

  const handleExport = async () => {
    setExporting(true);
    setError("");
    try {
      const blob = await exportItemsCSV();

      // Create download link
      const url = window.URL.createObjectURL(blob);
      const link = document.createElement("a");
      link.href = url;

      // Generate filename with current date
      const date = new Date().toISOString().split("T")[0];
      link.download = `items_export_${date}.csv`;

      // Trigger download
      document.body.appendChild(link);
      link.click();

      // Cleanup
      document.body.removeChild(link);
      window.URL.revokeObjectURL(url);

      toast.success("Export successful.");
    } catch (err) {
      setError("Failed to export products");
      console.error(err);
      toast.error("Export failed. Please try again.");
    } finally {
      setExporting(false);
    }
  };

  const handleImportItems = async (itemsFromExcel) => {
    try {
      const formattedItems = itemsFromExcel.map((item) => {
        const get = (...keys) => {
          for (const k of keys) {
            if (
              k in item &&
              item[k] !== null &&
              item[k] !== undefined &&
              item[k] !== ""
            ) {
              return item[k];
            }
          }
          return undefined;
        };

        const name = get("name", "Name", "Nama", "nama") || "";
        const description =
          get("description", "Description", "desc", "Desc") || null;

        const stockRaw = get("stock", "Stock", "STOCK");
        const buyRaw = get(
          "buy_price",
          "buyPrice",
          "BuyPrice",
          "Buyprice",
          "Buy_Price",
        );
        const priceRaw = get("price", "Price", "PRICE");
        const imageRaw = get(
          "image_url",
          "imageurl",
          "ImageUrl",
          "ImageURL",
          "image",
        );

        const safeNumber = (n) => (Number.isFinite(Number(n)) ? Number(n) : 0);

        return {
          name: name.toString().trim(),
          description: description ? description.toString().trim() : null,
          stock: safeNumber(stockRaw),
          buy_price: safeNumber(buyRaw),
          price: safeNumber(priceRaw),
          image_url: imageRaw ? imageRaw.toString().trim() : null,
        };
      });

      const chunkSize = 400;
      const chunks = [];
      for (let i = 0; i < formattedItems.length; i += chunkSize) {
        chunks.push(formattedItems.slice(i, i + chunkSize));
      }

      let totalSuccess = 0;
      for (let i = 0; i < chunks.length; i++) {
        const batch = chunks[i];

        try {
          await importItems(batch);
          totalSuccess += batch.length;
        } catch (err) {
          console.error(
            `Failed to upload batch ${i + 1}:`,
            err.response?.data || err.message,
          );
        }
      }

      toast.success(`Import completed. Total items imported: ${totalSuccess}`);
      setSearchQuery("");
      setCurrentPage(1);
      fetchItems(1, "");
      setIsImportModalOpen(false);
    } catch (err) {
      setError("Failed to import items from Excel");
      console.error(err);
    }
  };

  return (
    <div className="mx-auto min-h-screen max-w-7xl p-4 text-slate-800 sm:p-6 lg:p-8">
      <div className="mb-6">
        <div className="mb-1 flex items-center gap-3">
          <div className="flex size-11 items-center justify-center rounded-xl bg-red-50 text-red-600 ring-1 ring-red-100">
            <Package className="h-5 w-5" />
          </div>
          <h1 className="text-2xl font-extrabold tracking-tight text-slate-900 sm:text-3xl">
            Products &amp; Inventory
          </h1>
        </div>
        <p className="text-xs text-slate-500 sm:text-sm">
          Manage product catalog, selling prices, and warehouse stock.
        </p>
      </div>

      <div className="mb-4 flex flex-col gap-2 sm:flex-row">
        <Button
          variant="primary"
          icon={Plus}
          onClick={handleAdd}
          className="w-full sm:w-auto"
        >
          Add Product
        </Button>
        <Button
          variant="ghost"
          icon={FileUp}
          onClick={() => setIsImportModalOpen(true)}
          className="w-full sm:w-auto"
        >
          Import Excel
        </Button>
        <Button
          variant="ghost"
          icon={FileDown}
          onClick={handleExport}
          disabled={exporting || totalItems === 0}
          loading={exporting}
          className="w-full sm:w-auto"
        >
          {exporting ? "Downloading..." : "Export CSV"}
        </Button>
      </div>

      <div className="mb-4">
        <div className="relative">
          <div className="pointer-events-none absolute inset-y-0 left-0 flex items-center pl-3.5">
            <Search className="h-4 w-4 text-slate-400" />
          </div>
          <input
            type="text"
            placeholder="Search products by name..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="w-full rounded-xl border border-[#d8dee8] bg-white py-2.5 pl-10 pr-3 text-sm text-slate-900 placeholder-slate-400 shadow-sm outline-none transition-all focus:border-red-500 focus:ring-4 focus:ring-red-500/10"
          />
        </div>
        <p className="mt-1.5 text-xs font-medium text-slate-500">
          Total: {totalItems} registered products
        </p>
      </div>

      {error && <p className="mb-2 text-sm text-red-600">{error}</p>}

      {loading ? (
        <div className="flex items-center justify-center py-12">
          <div className="h-8 w-8 animate-spin rounded-full border-b-2 border-red-600"></div>
        </div>
      ) : items.length === 0 ? (
        <div className="rounded-2xl border border-[#e8ecf2] bg-white py-12 text-center shadow-sm">
          <p className="text-sm text-slate-400">
            {searchQuery
              ? "No products matched your search"
              : "No products found"}
          </p>
        </div>
      ) : (
        <div className="overflow-x-auto">
          <ItemTable
            items={items}
            onEdit={handleEdit}
            onDelete={(id) => setDeleteTarget(id)}
          />

          <Pagination
            currentPage={currentPage}
            totalPages={totalPages}
            totalItems={totalItems}
            itemsPerPage={itemsPerPage}
            currentItemsCount={items.length}
            onNext={() => setCurrentPage((p) => Math.min(p + 1, totalPages))}
            onPrevious={() => setCurrentPage((p) => Math.max(p - 1, 1))}
            onPageChange={setCurrentPage}
          />
        </div>
      )}

      <ItemForm
        isOpen={isModalOpen}
        onClose={() => setIsModalOpen(false)}
        onSubmit={handleSubmit}
        initialData={selectedItem}
      />

      <ImportModal
        isOpen={isImportModalOpen}
        onClose={() => setIsImportModalOpen(false)}
        onImport={handleImportItems}
      />

      <ConfirmDialog
        isOpen={!!deleteTarget}
        onClose={() => setDeleteTarget(null)}
        onConfirm={() => handleDelete(deleteTarget)}
        title="Delete Product"
        message="Are you sure you want to delete this product? Inventory and product data will be permanently removed."
        confirmText="Yes, Delete"
        variant="danger"
      />
    </div>
  );
}
