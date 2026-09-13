// D:\project\js\react\kd-frontend\src\components\ImportItems.jsx
import { useState } from "react";
import * as XLSX from "xlsx";

export default function ImportItems({ onImport }) {
  const [file, setFile] = useState(null);
  const [error, setError] = useState("");

  const handleFileChange = (e) => {
    setFile(e.target.files[0]);
    setError("");
  };

  const handleImport = () => {
    if (!file) {
      setError("Pilih file Excel terlebih dahulu");
      return;
    }

    const reader = new FileReader();
    reader.onload = (evt) => {
      const data = evt.target.result;
      // NOTE: gunakan array buffer yang lebih reliable di banyak browser
      const workbook = XLSX.read(data, { type: "array" });
      const sheetName = workbook.SheetNames[0];
      const sheet = workbook.Sheets[sheetName];

      // defval: "" -> pastikan sel kosong tidak diabaikan
      const rows = XLSX.utils.sheet_to_json(sheet, { defval: "" });

      if (!rows.length) {
        setError("File kosong atau tidak ada data yang bisa dibaca");
        return;
      }

      // Kirim rows mentah ke parent, biarkan parent melakukan normalisasi/mapping
      onImport(rows);
    };

    // read as array buffer
    reader.readAsArrayBuffer(file);
  };

  return (
    <div className="p-4 border border-gray-200 rounded-lg bg-white">
      <label className="block mb-2 text-xs font-semibold text-gray-700">
        File Excel (.xlsx / .xls)
      </label>
      <input
        type="file"
        accept=".xlsx, .xls"
        onChange={handleFileChange}
        className="mb-4 text-xs text-gray-700 block w-full file:mr-3 file:py-1.5 file:px-3 file:rounded-md file:border-0 file:text-xs file:font-semibold file:bg-gray-100 file:text-gray-700 hover:file:bg-gray-200"
      />

      <button
        onClick={handleImport}
        className="w-full bg-red-600 hover:bg-red-700 text-white font-bold py-2 px-4 rounded-lg shadow-sm text-sm transition-colors"
      >
        Mulai Import Data
      </button>

      {error && <p className="text-red-600 text-xs font-medium mt-2">{error}</p>}
    </div>
  );
}
