import React, { useState, useEffect, useRef } from "react";
import { ChevronDown, Check, Search, X } from "lucide-react";

/**
 * A reusable select component with search functionality.
 *
 * @param {Object} props
 * @param {Array} props.options - Array of objects with { id, name }
 * @param {string|number} props.value - Currently selected value (id)
 * @param {function} props.onChange - Callback when value changes
 * @param {function} props.onSearch - Callback for search input change
 * @param {string} props.selectedLabel - Label of selected item if not in options
 * @param {string} props.placeholder - Placeholder text
 * @param {string} props.label - Label text
 * @param {string} props.className - Additional classes
 * @param {boolean} props.disabled - Whether the select is disabled
 */
const SearchableSelect = ({
  options = [],
  value,
  onChange,
  onSearch,
  selectedLabel,
  placeholder = "Select...",
  label,
  className = "",
  disabled = false,
  onLoadMore,
  hasMore = false,
  loadingMore = false,
}) => {
  const [isOpen, setIsOpen] = useState(false);
  const [searchTerm, setSearchTerm] = useState("");
  const [filteredOptions, setFilteredOptions] = useState(options);
  const wrapperRef = useRef(null);
  const inputRef = useRef(null);

  // Find selected option object or use selectedLabel
  const selectedOption = options.find((opt) => opt.id === value);
  const displayLabel = selectedOption
    ? selectedOption.name
    : selectedLabel || placeholder;

  // Determine which options to display: local filtered or raw options (if server-side search)
  // If onSearch is provided, we assume the parent handles filtering and passes updated options.
  // If no onSearch, we filter locally.
  const displayOptions = onSearch ? options : filteredOptions;

  // Local filtering effect
  useEffect(() => {
    if (!onSearch) {
      setFilteredOptions(
        options.filter((opt) =>
          opt.name.toLowerCase().includes(searchTerm.toLowerCase()),
        ),
      );
    }
  }, [searchTerm, options, onSearch]);

  // Server-side search trigger effect
  useEffect(() => {
    if (onSearch) {
      const timer = setTimeout(() => {
        onSearch(searchTerm);
      }, 300); // Debounce search
      return () => clearTimeout(timer);
    }
  }, [searchTerm, onSearch]);

  // Handle click outside to close dropdown
  useEffect(() => {
    function handleClickOutside(event) {
      if (wrapperRef.current && !wrapperRef.current.contains(event.target)) {
        setIsOpen(false);
        setSearchTerm(""); // Reset search on close
      }
    }
    document.addEventListener("mousedown", handleClickOutside);
    return () => {
      document.removeEventListener("mousedown", handleClickOutside);
    };
  }, []);

  // Autofocus input when opened
  useEffect(() => {
    if (isOpen && inputRef.current) {
      inputRef.current.focus();
    }
  }, [isOpen]);

  const handleSelect = (option) => {
    onChange(option.id);
    setIsOpen(false);
    setSearchTerm("");
  };

  const handleClear = (e) => {
    e.stopPropagation();
    onChange("");
  };

  return (
    <div
      className={`relative ${isOpen ? "z-50" : "z-0"} ${className}`}
      ref={wrapperRef}
    >
      {label && (
        <label className="mb-2 ml-1 block text-xs font-bold uppercase tracking-widest text-slate-500">
          {label}
        </label>
      )}

      {/* Trigger Button */}
      <div
        className={`
          flex w-full cursor-pointer items-center justify-between rounded-xl border bg-white px-3.5 py-2.5 transition-colors
          ${disabled ? "cursor-not-allowed bg-slate-100 opacity-60" : "hover:border-slate-400"}
          ${isOpen ? "border-red-500 ring-4 ring-red-500/10" : "border-[#d8dee8]"}
        `}
        onClick={() => !disabled && setIsOpen(!isOpen)}
      >
        <span
          className={`block truncate text-sm font-medium ${
            !selectedOption && !selectedLabel
              ? "text-slate-400"
              : "text-slate-900"
          }`}
        >
          {displayLabel}
        </span>

        <div className="ml-2 flex items-center gap-1.5">
          {value && !disabled && (
            <button
              onClick={handleClear}
              className="rounded-full p-1 text-slate-400 transition-colors hover:bg-slate-100 hover:text-red-600"
              title="Clear selection"
            >
              <X size={14} strokeWidth={2.5} />
            </button>
          )}
          <ChevronDown
            size={16}
            className={`text-slate-400 transition-transform duration-200 ${
              isOpen ? "rotate-180 text-red-600" : ""
            }`}
          />
        </div>
      </div>

      {/* Dropdown Menu */}
      {isOpen && (
        <div className="absolute z-50 mt-1.5 w-full overflow-hidden rounded-xl border border-[#e8ecf2] bg-white shadow-xl">
          {/* Search Input Container */}
          <div className="sticky top-0 z-10 border-b border-[#eef1f6] bg-white p-2">
            <div className="group relative">
              <div className="pointer-events-none absolute inset-y-0 left-0 flex items-center pl-3">
                <Search
                  size={14}
                  className="text-slate-400 transition-colors group-focus-within:text-red-500"
                />
              </div>
              <input
                ref={inputRef}
                type="text"
                className="block w-full rounded-lg border border-[#e2e7ef] bg-slate-50 py-1.5 pl-8 pr-3 text-xs text-slate-900 placeholder-slate-400 transition-colors focus:border-red-500 focus:outline-none focus:ring-2 focus:ring-red-500/15"
                placeholder="Search items..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                onClick={(e) => e.stopPropagation()}
              />
            </div>
          </div>

          {/* Options List */}
          <div className="max-h-56 overflow-auto">
            {displayOptions.length === 0 ? (
              <div className="px-4 py-6 text-center text-xs italic text-slate-400">
                No results for "{searchTerm}"
              </div>
            ) : (
              <div className="py-1">
                {displayOptions.map((option) => (
                  <div
                    key={option.id}
                    className={`relative cursor-pointer select-none py-2 pl-3 pr-9 text-xs transition-colors ${
                      value === option.id
                        ? "bg-red-50 font-bold text-red-600"
                        : "text-slate-700 hover:bg-slate-50 hover:text-slate-900"
                    }`}
                    onClick={() => handleSelect(option)}
                  >
                    <span className="block truncate">{option.name}</span>
                    {value === option.id && (
                      <span className="absolute inset-y-0 right-0 flex items-center pr-3 text-red-600">
                        <Check size={14} strokeWidth={3} />
                      </span>
                    )}
                  </div>
                ))}
                {onLoadMore && hasMore && (
                  <button
                    className="w-full border-t border-[#eef1f6] bg-white px-4 py-2.5 text-center text-xs font-semibold text-red-600 transition-colors hover:bg-red-50"
                    onClick={(e) => {
                      e.stopPropagation();
                      if (!loadingMore) onLoadMore();
                    }}
                    disabled={loadingMore}
                  >
                    {loadingMore ? (
                      <span className="flex items-center justify-center gap-2">
                        <div className="h-3 w-3 animate-spin rounded-full border-2 border-red-500 border-t-transparent"></div>
                        Loading...
                      </span>
                    ) : (
                      "View More items"
                    )}
                  </button>
                )}
              </div>
            )}
          </div>
        </div>
      )}
    </div>
  );
};

export default SearchableSelect;
