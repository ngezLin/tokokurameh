import React from "react";

export default function ItemTable({ items, onEdit, onDelete }) {
  const formatCurrency = (value) =>
    new Intl.NumberFormat("id-ID", {
      style: "currency",
      currency: "IDR",
    }).format(value);

  return (
    <div className="w-full bg-white border border-gray-200 rounded-lg shadow-sm overflow-hidden">
      <table className="w-full text-sm border-collapse">
        <thead className="hidden sm:table-header-group">
          <tr className="bg-gray-50 border-b border-gray-200 text-gray-600 text-xs uppercase font-bold tracking-wider">
            <th className="p-3 text-left w-16">ID</th>
            <th className="p-3 text-left">Product Name</th>
            <th className="p-3 text-center w-28">Track Stock</th>
            <th className="p-3 text-center w-24">Stock</th>
            <th className="p-3 text-left">Cost Price</th>
            <th className="p-3 text-left">Selling Price</th>
            <th className="p-3 text-center w-36">Actions</th>
          </tr>
        </thead>
        <tbody className="block sm:table-row-group divide-y divide-gray-100">
          {items.map((it) => (
            <tr
              key={it.id}
              className="block sm:table-row bg-white hover:bg-red-50/20 transition-colors"
            >
              <td className="flex justify-between sm:table-cell p-3 sm:text-center text-gray-500 font-medium">
                <span className="font-semibold sm:hidden text-gray-400">
                  ID
                </span>
                <span>{it.id}</span>
              </td>
              <td className="flex justify-between sm:table-cell p-3 break-words">
                <span className="font-semibold sm:hidden text-gray-400">
                  Name
                </span>
                <span className="text-right sm:text-left font-semibold text-gray-900">
                  {it.name}
                </span>
              </td>
              <td className="flex justify-between items-center sm:table-cell p-3">
                <span className="font-semibold sm:hidden text-gray-400">
                  Track Stock
                </span>
                <span className="text-right sm:text-center">
                  {it.is_stock_managed ? (
                    <span className="bg-emerald-50 text-emerald-700 text-xs font-semibold px-2 py-0.5 rounded border border-emerald-200">
                      Yes
                    </span>
                  ) : (
                    <span className="bg-gray-100 text-gray-600 text-xs font-medium px-2 py-0.5 rounded border border-gray-200">
                      No
                    </span>
                  )}
                </span>
              </td>
              <td className="flex justify-between sm:table-cell p-3 text-gray-800 font-medium">
                <span className="font-semibold sm:hidden text-gray-400">
                  Stock
                </span>
                <span className="text-right sm:text-center font-bold">
                  {it.is_stock_managed ? it.stock : "-"}
                </span>
              </td>
              <td className="flex justify-between sm:table-cell p-3 text-gray-600 font-medium">
                <span className="font-semibold sm:hidden text-gray-400">
                  Cost Price
                </span>
                <span className="text-right sm:text-left whitespace-nowrap">
                  {formatCurrency(it.buy_price)}
                </span>
              </td>
              <td className="flex justify-between sm:table-cell p-3 text-gray-900 font-bold">
                <span className="font-semibold sm:hidden text-gray-400">
                  Selling Price
                </span>
                <span className="text-right sm:text-left whitespace-nowrap text-red-600">
                  {formatCurrency(it.price)}
                </span>
              </td>
              <td className="flex justify-end sm:table-cell p-3 sm:text-center">
                <div className="flex items-center sm:justify-center gap-1.5">
                  <button
                    onClick={() => onEdit(it)}
                    className="bg-amber-50 hover:bg-amber-100 text-amber-700 border border-amber-200 font-semibold px-2.5 py-1 rounded text-xs transition-colors"
                  >
                    Edit
                  </button>
                  <button
                    onClick={() => onDelete(it.id)}
                    className="bg-red-50 hover:bg-red-600 hover:text-white text-red-600 border border-red-200 font-semibold px-2.5 py-1 rounded text-xs transition-colors"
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
