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
      setError("Please select an Excel file first");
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
        setError("File is empty or contains no readable data");
        return;
      }

      // Kirim rows mentah ke parent, biarkan parent melakukan normalisasi/mapping
      onImport(rows);
    };

    // read as array buffer
    reader.readAsArrayBuffer(file);
  };

  return (
    <div className="rounded-xl border border-[#e8ecf2] bg-white p-4">
      <label className="mb-2 block text-xs font-semibold text-slate-600">
        File Excel (.xlsx / .xls)
      </label>
      <input
        type="file"
        accept=".xlsx, .xls"
        onChange={handleFileChange}
        className="mb-4 block w-full text-xs text-slate-700 file:mr-3 file:rounded-lg file:border-0 file:bg-slate-100 file:px-3 file:py-1.5 file:text-xs file:font-semibold file:text-slate-700 hover:file:bg-slate-200"
      />

      <button
        onClick={handleImport}
        className="w-full rounded-xl bg-red-600 px-4 py-2 text-sm font-bold text-white shadow-sm shadow-red-600/20 transition-colors hover:bg-red-700"
      >
        Start Importing Data
      </button>

      {error && <p className="mt-2 text-xs font-medium text-red-600">{error}</p>}
    </div>
  );
}
