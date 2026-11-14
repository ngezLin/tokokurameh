import React from "react";

export default function ItemTable({ items, onEdit, onDelete }) {
  const formatCurrency = (value) =>
    new Intl.NumberFormat("id-ID", {
      style: "currency",
      currency: "IDR",
    }).format(value);

  return (
    <div className="w-full overflow-hidden rounded-2xl border border-[#e8ecf2] bg-white shadow-[0_1px_2px_rgba(15,23,42,0.04),0_16px_34px_-24px_rgba(15,23,42,0.18)]">
      <table className="w-full border-collapse text-sm">
        <thead className="hidden sm:table-header-group">
          <tr className="border-b border-[#eef1f6] bg-slate-50/80 text-[11px] font-bold uppercase tracking-wider text-slate-500">
            <th className="w-16 p-3.5 text-left">ID</th>
            <th className="p-3.5 text-left">Product Name</th>
            <th className="w-28 p-3.5 text-center">Track Stock</th>
            <th className="w-24 p-3.5 text-center">Stock</th>
            <th className="p-3.5 text-left">Cost Price</th>
            <th className="p-3.5 text-left">Selling Price</th>
            <th className="w-36 p-3.5 text-center">Actions</th>
          </tr>
        </thead>
        <tbody className="block divide-y divide-[#f1f4f9] sm:table-row-group">
          {items.map((it) => (
            <tr
              key={it.id}
              className="block bg-white transition-colors hover:bg-red-50/30 sm:table-row"
            >
              <td className="flex justify-between p-3.5 text-slate-500 sm:table-cell sm:text-center">
                <span className="font-semibold text-slate-400 sm:hidden">
                  ID
                </span>
                <span className="font-mono text-xs">{it.id}</span>
              </td>
              <td className="flex justify-between p-3.5 break-words sm:table-cell">
                <span className="font-semibold text-slate-400 sm:hidden">
                  Name
                </span>
                <span className="text-right font-semibold text-slate-900 sm:text-left">
                  {it.name}
                </span>
              </td>
              <td className="flex items-center justify-between p-3.5 sm:table-cell">
                <span className="font-semibold text-slate-400 sm:hidden">
                  Track Stock
                </span>
                <span className="text-right sm:text-center">
                  {it.is_stock_managed ? (
                    <span className="rounded-full border border-emerald-200 bg-emerald-50 px-2.5 py-0.5 text-xs font-semibold text-emerald-700">
                      Yes
                    </span>
                  ) : (
                    <span className="rounded-full border border-slate-200 bg-slate-100 px-2.5 py-0.5 text-xs font-medium text-slate-600">
                      No
                    </span>
                  )}
                </span>
              </td>
              <td className="flex justify-between p-3.5 font-medium text-slate-800 sm:table-cell">
                <span className="font-semibold text-slate-400 sm:hidden">
                  Stock
                </span>
                <span className="text-right font-bold tabular-nums sm:text-center">
                  {it.is_stock_managed ? it.stock : "-"}
                </span>
              </td>
              <td className="flex justify-between p-3.5 font-medium text-slate-600 sm:table-cell">
                <span className="font-semibold text-slate-400 sm:hidden">
                  Cost Price
                </span>
                <span className="whitespace-nowrap text-right sm:text-left">
                  {formatCurrency(it.buy_price)}
                </span>
              </td>
              <td className="flex justify-between p-3.5 font-bold text-slate-900 sm:table-cell">
                <span className="font-semibold text-slate-400 sm:hidden">
                  Selling Price
                </span>
                <span className="whitespace-nowrap text-right text-red-600 sm:text-left">
                  {formatCurrency(it.price)}
                </span>
              </td>
              <td className="flex justify-end p-3.5 sm:table-cell sm:text-center">
                <div className="flex items-center gap-1.5 sm:justify-center">
                  <button
                    onClick={() => onEdit(it)}
                    className="rounded-lg border border-amber-200 bg-amber-50 px-2.5 py-1 text-xs font-semibold text-amber-700 transition-colors hover:bg-amber-100"
                  >
                    Edit
                  </button>
                  <button
                    onClick={() => onDelete(it.id)}
                    className="rounded-lg border border-red-200 bg-red-50 px-2.5 py-1 text-xs font-semibold text-red-600 transition-colors hover:bg-red-600 hover:text-white"
                  >
                    Delete
                  </button>
                </div>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
