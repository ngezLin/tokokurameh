import React from "react";

export default function Pagination({
  currentPage,
  totalPages,
  totalItems,
  itemsPerPage,
  currentItemsCount,
  onNext,
  onPrevious,
  onPageChange,
}) {
  const getPageNumbers = () => {
    const pages = [];
    const maxPagesToShow = 5;

    if (totalPages <= maxPagesToShow) {
      for (let i = 1; i <= totalPages; i++) {
        pages.push(i);
      }
    } else {
      pages.push(1);

      let startPage = Math.max(2, currentPage - 1);
      let endPage = Math.min(totalPages - 1, currentPage + 1);

      if (startPage > 2) {
        pages.push("...");
      }

      for (let i = startPage; i <= endPage; i++) {
        pages.push(i);
      }

      if (endPage < totalPages - 1) {
        pages.push("...");
      }

      pages.push(totalPages);
    }

    return pages;
  };

  const navBtn = (disabled) =>
    `rounded-xl border px-3 py-1.5 text-xs font-semibold transition-colors ${
      disabled
        ? "cursor-not-allowed border-[#e8ecf2] bg-slate-50 text-slate-400"
        : "border-[#dfe4ec] bg-white text-slate-700 hover:bg-slate-50"
    }`;

  return (
    <div className="mt-4 flex flex-col items-center justify-between gap-4 sm:flex-row">
      <div className="text-xs text-slate-500">
        Menampilkan{" "}
        <span className="font-semibold text-slate-900">
          {currentItemsCount > 0 ? (currentPage - 1) * itemsPerPage + 1 : 0}
        </span>{" "}
        -{" "}
        <span className="font-semibold text-slate-900">
          {Math.min(currentPage * itemsPerPage, totalItems)}
        </span>{" "}
        dari <span className="font-semibold text-slate-900">{totalItems}</span>{" "}
        item
      </div>

      <div className="flex items-center gap-1.5">
        <button
          onClick={onPrevious}
          disabled={currentPage === 1}
          className={navBtn(currentPage === 1)}
        >
          Previous
        </button>

        <div className="flex gap-1">
          {getPageNumbers().map((page, index) =>
            page === "..." ? (
              <span
                key={`ellipsis-${index}`}
                className="px-2 py-1 text-xs text-slate-400"
              >
                ...
              </span>
            ) : (
              <button
                key={page}
                onClick={() => onPageChange(page)}
                className={`min-w-[34px] rounded-xl border px-2.5 py-1.5 text-xs font-semibold transition-colors ${
                  currentPage === page
                    ? "border-red-600 bg-red-600 text-white shadow-sm shadow-red-600/20"
                    : "border-[#dfe4ec] bg-white text-slate-700 hover:bg-slate-50"
                }`}
              >
                {page}
              </button>
            ),
          )}
        </div>

        <button
          onClick={onNext}
          disabled={currentPage >= totalPages}
          className={navBtn(currentPage >= totalPages)}
        >
          Next
        </button>
      </div>
    </div>
  );
}
