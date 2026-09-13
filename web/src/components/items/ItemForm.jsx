import { useState, useEffect, useRef } from "react";
import toast from "react-hot-toast";
import { uploadImage } from "../../services/itemService";
import { BASE_URL } from "../../services/api";
import { compressImage } from "../../utils/imageCompression";
import { motion, AnimatePresence } from "framer-motion";
import {
  X,
  Package,
  Info,
  DollarSign,
  Box,
  CheckCircle2,
  Camera,
  Link,
  Loader2,
} from "lucide-react";
import Input from "../common/Input";

export default function ItemForm({
  isOpen,
  onClose,
  onSubmit,
  initialData,
  items = [],
}) {
  const [form, setForm] = useState({
    name: "",
    description: "",
    stock: 0,
    is_stock_managed: true,
    buy_price: 0,
    price: 0,
    image_url: "",
  });

  const [nameError, setNameError] = useState("");
  const [isUploading, setIsUploading] = useState(false);
  const fileInputRef = useRef(null);

  useEffect(() => {
    if (initialData) {
      setForm({
        ...initialData,
        image_url: initialData.image_url || "",
        is_stock_managed:
          initialData.is_stock_managed !== undefined
            ? initialData.is_stock_managed
            : true,
      });
    } else {
      setForm({
        name: "",
        description: "",
        stock: 0,
        is_stock_managed: true,
        buy_price: 0,
        price: 0,
        image_url: "",
      });
    }
    setNameError("");
  }, [initialData, isOpen]);

  const handleChange = (e) => {
    const { name, value, type, checked } = e.target;
    const newValue =
      type === "checkbox" ? checked : type === "number" ? Number(value) : value;

    setForm((prev) => ({
      ...prev,
      [name]: newValue,
    }));

    if (name === "name") {
      const duplicate = items.some(
        (i) =>
          i.name.toLowerCase() === newValue.toLowerCase() && i.id !== form.id,
      );
      setNameError(duplicate ? "Nama item sudah ada!" : "");
    }
  };

  const handleSubmit = (e) => {
    e.preventDefault();

    if (isUploading) {
      toast("Sedang mengupload gambar, mohon tunggu.");
      return;
    }

    if (
      items.some(
        (i) =>
          i.name.toLowerCase() === form.name.toLowerCase() && i.id !== form.id,
      )
    ) {
      toast.error("Nama item sudah ada! Silakan gunakan nama lain.");
      return;
    }

    onSubmit(form);
    onClose();
  };

  const handleImageChange = async (e) => {
    const file = e.target.files[0];
    if (!file) return;

    if (!file.type.startsWith("image/")) {
      toast.error("Format file harus berupa gambar");
      return;
    }

    try {
      setIsUploading(true);
      const compressedFile = await compressImage(file, 800, 800, 0.7);
      const res = await uploadImage(compressedFile);

      if (res && res.url) {
        setForm((prev) => ({
          ...prev,
          image_url: res.url,
        }));
        toast.success("Gambar berhasil di-upload!");
      } else {
        throw new Error("Invalid response format from server");
      }
    } catch (err) {
      console.error("Image upload error:", err);
      toast.error("Gagal mengupload gambar");
    } finally {
      setIsUploading(false);
      if (fileInputRef.current) fileInputRef.current.value = "";
    }
  };

  return (
    <AnimatePresence>
      {isOpen && (
        <div className="fixed inset-0 z-[100] flex items-center justify-center p-4">
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            onClick={onClose}
            className="absolute inset-0 bg-black/40"
          />

          <motion.div
            initial={{ opacity: 0, scale: 0.98, y: 10 }}
            animate={{ opacity: 1, scale: 1, y: 0 }}
            exit={{ opacity: 0, scale: 0.98, y: 10 }}
            className="relative w-full max-w-lg bg-white border border-gray-200 rounded-xl shadow-2xl overflow-hidden"
          >
            {/* Header */}
            <div className="px-6 py-4 border-b border-gray-100 flex items-center justify-between bg-white">
              <div className="flex items-center gap-3">
                <div className="p-2 bg-red-50 text-red-600 border border-red-100 rounded-lg">
                  {initialData ? (
                    <Box className="w-5 h-5" />
                  ) : (
                    <Package className="w-5 h-5" />
                  )}
                </div>
                <div>
                  <h2 className="text-lg font-bold text-gray-900 leading-tight">
                    {initialData ? "Ubah Data Produk" : "Tambah Produk Baru"}
                  </h2>
                  <p className="text-xs text-gray-500">
                    Lengkapi informasi katalog dan stok barang
                  </p>
                </div>
              </div>
              <button
                onClick={onClose}
                className="p-1.5 hover:bg-gray-100 text-gray-400 hover:text-gray-600 rounded-lg transition-colors"
                aria-label="Tutup modal"
              >
                <X className="w-5 h-5" />
              </button>
            </div>

            <form
              onSubmit={handleSubmit}
              className="px-6 py-5 space-y-4 max-h-[80vh] overflow-y-auto"
            >
              <div className="grid grid-cols-1 gap-4">
                {/* Basic Info */}
                <Input
                  label="Nama Produk"
                  name="name"
                  icon={Package}
                  value={form.name}
                  onChange={handleChange}
                  error={nameError}
                  placeholder="Contoh: Semen Gresik 40kg"
                  required
                />

                <div className="space-y-1">
                  <label className="block text-xs font-semibold text-gray-700 flex items-center gap-1.5">
                    <Info className="w-3.5 h-3.5 text-gray-400" /> Deskripsi (Opsional)
                  </label>
                  <textarea
                    name="description"
                    value={form.description || ""}
                    onChange={handleChange}
                    rows={2}
                    placeholder="Keterangan ukuran, spesifikasi, atau lokasi rak..."
                    className="block w-full px-3 py-2 bg-white border border-gray-300 rounded-lg text-gray-900 placeholder-gray-400 focus:outline-none focus:ring-2 focus:ring-red-500/20 focus:border-red-500 transition-colors text-sm resize-none"
                  />
                </div>

                {/* Stock Management */}
                <div className="flex items-center gap-4 bg-gray-50 p-3.5 rounded-lg border border-gray-200">
                  <div className="flex-1 space-y-0.5">
                    <label className="text-xs font-bold text-gray-900 flex items-center gap-1.5">
                      <Box className="w-4 h-4 text-red-600" /> Pantau Stok
                    </label>
                    <p className="text-[11px] text-gray-500">
                      Aktifkan jika barang memiliki jumlah fisik yang perlu dicatat
                    </p>
                  </div>
                  <label className="relative inline-flex items-center cursor-pointer">
                    <input
                      type="checkbox"
                      name="is_stock_managed"
                      checked={form.is_stock_managed}
                      onChange={handleChange}
                      className="sr-only peer"
                    />
                    <div className="w-10 h-5 bg-gray-300 peer-focus:outline-none rounded-full peer peer-checked:after:translate-x-full peer-checked:after:border-white after:content-[''] after:absolute after:top-[2px] after:start-[2px] after:bg-white after:rounded-full after:h-4 after:w-4 after:transition-all peer-checked:bg-red-600"></div>
                  </label>
                </div>

                {form.is_stock_managed && (
                  <div>
                    <Input
                      label="Jumlah Stok Awal"
                      name="stock"
                      type="number"
                      icon={Box}
                      value={form.stock}
                      onChange={handleChange}
                      placeholder="0"
                      required
                    />
                  </div>
                )}

                {/* Pricing Grid */}
                <div className="grid grid-cols-2 gap-3">
                  <Input
                    label="Harga Modal (Rp)"
                    name="buy_price"
                    type="number"
                    icon={DollarSign}
                    value={form.buy_price}
                    onChange={handleChange}
                    placeholder="0"
                    required
                  />
                  <Input
                    label="Harga Jual (Rp)"
                    name="price"
                    type="number"
                    icon={DollarSign}
                    value={form.price}
                    onChange={handleChange}
                    placeholder="0"
                    required
                  />
                </div>

                {/* Image Section */}
                <div className="space-y-2">
                  <label className="block text-xs font-semibold text-gray-700">
                    Foto Produk (Opsional)
                  </label>
                  <div className="flex flex-col gap-3">
                    {/* Image Preview / Dropzone */}
                    <div className="relative overflow-hidden bg-gray-50 border-2 border-dashed border-gray-300 rounded-lg hover:border-red-400 transition-colors min-h-[120px] flex items-center justify-center p-4">
                      {form.image_url ? (
                        <div className="flex items-center gap-4 w-full">
                          <img
                            src={
                              String(form.image_url).startsWith("http")
                                ? form.image_url
                                : `${BASE_URL}${form.image_url}`
                            }
                            alt="Preview"
                            className="w-16 h-16 object-cover rounded-lg border border-gray-200"
                          />
                          <div className="flex-1 text-left">
                            <p className="text-xs font-bold text-gray-900">
                              Foto Terunggah
                            </p>
                            <button
                              type="button"
                              onClick={() =>
                                setForm((p) => ({ ...p, image_url: "" }))
                              }
                              className="text-xs text-red-600 font-semibold hover:underline mt-1 block"
                            >
                              Hapus Foto
                            </button>
                          </div>
                        </div>
                      ) : (
                        <div className="flex flex-col items-center text-center">
                          <Camera className="w-6 h-6 text-gray-400 mb-1" />
                          <p className="text-xs font-medium text-gray-600">
                            Klik untuk unggah foto dari galeri/kamera
                          </p>
                          <p className="text-[10px] text-gray-400 mt-0.5">
                            Format JPG, PNG, WEBP (Maks. 2MB)
                          </p>
                        </div>
                      )}

                      {!form.image_url && (
                        <input
                          type="file"
                          accept="image/*"
                          ref={fileInputRef}
                          onChange={handleImageChange}
                          disabled={isUploading}
                          className="absolute inset-0 opacity-0 cursor-pointer"
                        />
                      )}

                      {isUploading && (
                        <div className="absolute inset-0 bg-white/80 flex items-center justify-center gap-2">
                          <Loader2 className="w-5 h-5 text-red-600 animate-spin" />
                          <span className="text-xs font-semibold text-gray-800">
                            Mengunggah foto...
                          </span>
                        </div>
                      )}
                    </div>

                    <Input
                      icon={Link}
                      name="image_url"
                      value={form.image_url}
                      onChange={handleChange}
                      placeholder="Atau tempel URL gambar: https://..."
                      className="!py-1.5 !text-xs"
                    />
                  </div>
                </div>
              </div>

              {/* Action Buttons */}
              <div className="flex gap-2.5 pt-3 border-t border-gray-100">
                <button
                  type="button"
                  onClick={onClose}
                  className="flex-1 py-2 px-4 rounded-lg bg-white border border-gray-300 text-gray-700 font-semibold text-xs hover:bg-gray-50 transition-colors"
                >
                  Batal
                </button>
                <button
                  type="submit"
                  disabled={!!nameError || isUploading}
                  className="flex-[2] py-2 px-4 rounded-lg bg-red-600 hover:bg-red-700 text-white font-bold text-xs shadow-sm disabled:opacity-50 transition-colors flex items-center justify-center gap-1.5"
                >
                  {initialData ? (
                    <>
                      <Box className="w-4 h-4" /> Simpan Perubahan
                    </>
                  ) : (
                    <>
                      <CheckCircle2 className="w-4 h-4" /> Tambah Produk
                    </>
                  )}
                </button>
              </div>
            </form>
          </motion.div>
        </div>
      )}
    </AnimatePresence>
  );
}
