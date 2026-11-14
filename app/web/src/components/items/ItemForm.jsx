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
        toast.success("Image uploaded successfully!");
      } else {
        throw new Error("Invalid response format from server");
      }
    } catch (err) {
      console.error("Image upload error:", err);
      toast.error("Failed to upload image");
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
            className="absolute inset-0 bg-slate-900/40 backdrop-blur-[2px]"
          />

          <motion.div
            initial={{ opacity: 0, scale: 0.97, y: 10 }}
            animate={{ opacity: 1, scale: 1, y: 0 }}
            exit={{ opacity: 0, scale: 0.97, y: 10 }}
            className="relative w-full max-w-lg overflow-hidden rounded-2xl border border-[#e8ecf2] bg-white shadow-2xl"
          >
            {/* Header */}
            <div className="flex items-center justify-between border-b border-[#eef1f6] bg-white px-6 py-4">
              <div className="flex items-center gap-3">
                <div className="rounded-xl bg-red-50 p-2 text-red-600 ring-1 ring-red-100">
                  {initialData ? (
                    <Box className="h-5 w-5" />
                  ) : (
                    <Package className="h-5 w-5" />
                  )}
                </div>
                <div>
                  <h2 className="text-lg font-bold leading-tight tracking-tight text-slate-900">
                    {initialData ? "Edit Product" : "Add New Product"}
                  </h2>
                  <p className="text-xs text-slate-500">
                    Fill in catalog details and stock quantity
                  </p>
                </div>
              </div>
              <button
                onClick={onClose}
                className="rounded-lg p-1.5 text-slate-400 transition-colors hover:bg-slate-100 hover:text-slate-600"
                aria-label="Close modal"
              >
                <X className="h-5 w-5" />
              </button>
            </div>

            <form
              onSubmit={handleSubmit}
              className="max-h-[80vh] space-y-4 overflow-y-auto px-6 py-5"
            >
              <div className="grid grid-cols-1 gap-4">
                {/* Basic Info */}
                <Input
                  label="Product Name"
                  name="name"
                  icon={Package}
                  value={form.name}
                  onChange={handleChange}
                  error={nameError}
                  placeholder="e.g. Portland Cement 40kg"
                  required
                />

                <div className="space-y-1">
                  <label className="flex items-center gap-1.5 text-xs font-semibold text-slate-600">
                    <Info className="h-3.5 w-3.5 text-slate-400" /> Description
                    (Optional)
                  </label>
                  <textarea
                    name="description"
                    value={form.description || ""}
                    onChange={handleChange}
                    rows={2}
                    placeholder="Size details, specifications, or shelf location..."
                    className="block w-full resize-none rounded-xl border border-[#d8dee8] bg-white px-3.5 py-2.5 text-sm text-slate-900 placeholder-slate-400 transition-all focus:border-red-500 focus:outline-none focus:ring-4 focus:ring-red-500/10"
                  />
                </div>

                {/* Stock Management */}
                <div className="flex items-center gap-4 rounded-xl border border-[#e8ecf2] bg-slate-50 p-3.5">
                  <div className="flex-1 space-y-0.5">
                    <label className="flex items-center gap-1.5 text-xs font-bold text-slate-900">
                      <Box className="h-4 w-4 text-red-600" /> Track Stock
                    </label>
                    <p className="text-[11px] text-slate-500">
                      Enable if this product has physical stock count to track
                    </p>
                  </div>
                  <label className="relative inline-flex cursor-pointer items-center">
                    <input
                      type="checkbox"
                      name="is_stock_managed"
                      checked={form.is_stock_managed}
                      onChange={handleChange}
                      className="peer sr-only"
                    />
                    <div className="peer h-5 w-10 rounded-full bg-gray-300 after:absolute after:start-[2px] after:top-[2px] after:h-4 after:w-4 after:rounded-full after:bg-white after:transition-all after:content-[''] peer-checked:bg-red-600 peer-checked:after:translate-x-full peer-checked:after:border-white peer-focus:outline-none"></div>
                  </label>
                </div>

                {form.is_stock_managed && (
                  <div>
                    <Input
                      label="Initial Stock Quantity"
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
                    label="Cost Price (Rp)"
                    name="buy_price"
                    type="number"
                    icon={DollarSign}
                    value={form.buy_price}
                    onChange={handleChange}
                    placeholder="0"
                    required
                  />
                  <Input
                    label="Selling Price (Rp)"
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
                  <label className="block text-xs font-semibold text-slate-600">
                    Product Photo (Optional)
                  </label>
                  <div className="flex flex-col gap-3">
                    {/* Image Preview / Dropzone */}
                    <div className="relative flex min-h-[120px] items-center justify-center overflow-hidden rounded-xl border-2 border-dashed border-[#d8dee8] bg-slate-50 p-4 transition-colors hover:border-red-400">
                      {form.image_url ? (
                        <div className="flex w-full items-center gap-4">
                          <img
                            src={
                              String(form.image_url).startsWith("http")
                                ? form.image_url
                                : `${BASE_URL}${form.image_url}`
                            }
                            alt="Preview"
                            className="h-16 w-16 rounded-lg border border-[#e2e7ef] object-cover"
                          />
                          <div className="flex-1 text-left">
                            <p className="text-xs font-bold text-slate-900">
                              Uploaded Photo
                            </p>
                            <button
                              type="button"
                              onClick={() =>
                                setForm((p) => ({ ...p, image_url: "" }))
                              }
                              className="mt-1 block text-xs font-semibold text-red-600 hover:underline"
                            >
                              Remove Photo
                            </button>
                          </div>
                        </div>
                      ) : (
                        <div className="flex flex-col items-center text-center">
                          <Camera className="mb-1 h-6 w-6 text-slate-400" />
                          <p className="text-xs font-medium text-slate-600">
                            Click to upload photo from device
                          </p>
                          <p className="mt-0.5 text-[10px] text-slate-400">
                            JPG, PNG, WEBP formats (Max 2MB)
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
                          className="absolute inset-0 cursor-pointer opacity-0"
                        />
                      )}

                      {isUploading && (
                        <div className="absolute inset-0 flex items-center justify-center gap-2 bg-white/80">
                          <Loader2 className="h-5 w-5 animate-spin text-red-600" />
                          <span className="text-xs font-semibold text-slate-800">
                            Uploading photo...
                          </span>
                        </div>
                      )}
                    </div>

                    <Input
                      icon={Link}
                      name="image_url"
                      value={form.image_url}
                      onChange={handleChange}
                      placeholder="Or paste image URL: https://..."
                      className="!py-1.5 !text-xs"
                    />
                  </div>
                </div>
              </div>

              {/* Action Buttons */}
              <div className="flex gap-2.5 border-t border-[#eef1f6] pt-3">
                <button
                  type="button"
                  onClick={onClose}
                  className="flex-1 rounded-xl border border-[#dfe4ec] bg-white px-4 py-2 text-xs font-semibold text-slate-700 transition-colors hover:bg-slate-50"
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  disabled={!!nameError || isUploading}
                  className="flex flex-[2] items-center justify-center gap-1.5 rounded-xl bg-red-600 px-4 py-2 text-xs font-bold text-white shadow-sm shadow-red-600/20 transition-colors hover:bg-red-700 disabled:opacity-50"
                >
                  {initialData ? (
                    <>
                      <Box className="h-4 w-4" /> Save Changes
                    </>
                  ) : (
                    <>
                      <CheckCircle2 className="h-4 w-4" /> Add Product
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
