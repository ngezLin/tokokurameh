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
import { Plus, FileUp, FileDown, Search } from "lucide-react";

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

      toast.success("✅ Export successful!");
    } catch (err) {
      setError("Failed to export products");
      console.error(err);
      toast.error("❌ Export failed. Please try again.");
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
        console.log(`⏳ Upload batch ${i + 1} (${batch.length} items)`);

        try {
          await importItems(batch);
          totalSuccess += batch.length;
          console.log(`✅ Batch ${i + 1} succeeded`);
        } catch (err) {
          console.error(
            `❌ Failed to upload batch ${i + 1}:`,
            err.response?.data || err.message,
          );
        }
      }

      toast.success(`✅ Import completed! Total items imported: ${totalSuccess}`);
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
    <div className="p-4 sm:p-6 bg-[#f5f5f7] min-h-screen text-gray-800">
      <div className="mb-6">
        <h1 className="text-2xl sm:text-3xl font-extrabold text-gray-900 tracking-tight">
          Products & Inventory
        </h1>
        <p className="text-gray-500 text-xs sm:text-sm mt-0.5">
          Manage product catalog, selling prices, and warehouse stock.
        </p>
      </div>

      <div className="flex flex-col sm:flex-row gap-2 mb-4">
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
          <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
            <Search className="w-4 h-4 text-gray-400" />
          </div>
          <input
            type="text"
            placeholder="Search products by name..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="bg-white border border-gray-300 rounded-lg w-full pl-9 pr-3 py-2 text-sm text-gray-900 placeholder-gray-400 focus:ring-2 focus:ring-red-500/20 focus:border-red-500 outline-none transition-colors shadow-sm"
          />
        </div>
        <p className="text-xs text-gray-500 mt-1 font-medium">Total: {totalItems} registered products</p>
      </div>

      {error && <p className="text-red-600 text-sm mb-2">{error}</p>}

      {loading ? (
        <div className="flex justify-center items-center py-12">
          <div className="animate-spin rounded-full h-8 w-8 border-b-2 border-red-600"></div>
        </div>
      ) : items.length === 0 ? (
        <div className="text-center py-12 bg-white border border-gray-200 rounded-lg shadow-sm">
          <p className="text-gray-400 text-sm">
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
