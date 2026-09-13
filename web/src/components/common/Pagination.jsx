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

  return (
    <div className="flex flex-col sm:flex-row justify-between items-center mt-4 gap-4">
      <div className="text-xs text-gray-500">
        Menampilkan{" "}
        <span className="text-gray-900 font-semibold">
          {currentItemsCount > 0 ? (currentPage - 1) * itemsPerPage + 1 : 0}
        </span>{" "}
        -{" "}
        <span className="text-gray-900 font-semibold">
          {Math.min(currentPage * itemsPerPage, totalItems)}
        </span>{" "}
        dari <span className="text-gray-900 font-semibold">{totalItems}</span> item
      </div>

      <div className="flex items-center gap-1.5">
        <button
          onClick={onPrevious}
          disabled={currentPage === 1}
          className={`px-3 py-1.5 rounded-lg border text-xs font-semibold transition-colors ${
            currentPage === 1
              ? "bg-gray-100 border-gray-200 text-gray-400 cursor-not-allowed"
              : "bg-white border-gray-300 text-gray-700 hover:bg-gray-50"
          }`}
        >
          Previous
        </button>

        <div className="flex gap-1">
          {getPageNumbers().map((page, index) =>
            page === "..." ? (
              <span
                key={`ellipsis-${index}`}
                className="px-2 py-1 text-xs text-gray-400"
              >
                ...
              </span>
            ) : (
              <button
                key={page}
                onClick={() => onPageChange(page)}
                className={`min-w-[32px] px-2.5 py-1.5 rounded-lg border text-xs font-semibold transition-colors ${
                  currentPage === page
                    ? "bg-red-600 border-red-600 text-white shadow-sm"
                    : "bg-white border-gray-300 text-gray-700 hover:bg-gray-50"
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
          className={`px-3 py-1.5 rounded-lg border text-xs font-semibold transition-colors ${
            currentPage >= totalPages
              ? "bg-gray-100 border-gray-200 text-gray-400 cursor-not-allowed"
              : "bg-white border-gray-300 text-gray-700 hover:bg-gray-50"
          }`}
        >
          Next
        </button>
      </div>
    </div>
  );
}
