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
        <label className="block text-xs font-bold text-gray-500 uppercase tracking-widest mb-2 ml-1">
          {label}
        </label>
      )}

      {/* Trigger Button */}
      <div
        className={`
          w-full bg-white border rounded-lg px-3 py-2 flex items-center justify-between cursor-pointer transition-colors
          ${disabled ? "opacity-50 cursor-not-allowed bg-gray-100" : "hover:border-gray-400"}
          ${isOpen ? "border-red-500 ring-2 ring-red-500/20" : "border-gray-300"}
        `}
        onClick={() => !disabled && setIsOpen(!isOpen)}
      >
        <span
          className={`block truncate text-sm font-medium ${!selectedOption && !selectedLabel ? "text-gray-400" : "text-gray-900"}`}
        >
          {displayLabel}
        </span>

        <div className="flex items-center gap-1.5 ml-2">
          {value && !disabled && (
            <button
              onClick={handleClear}
              className="p-1 hover:bg-gray-100 rounded-full text-gray-400 hover:text-red-600 transition-colors"
              title="Clear selection"
            >
              <X size={14} strokeWidth={2.5} />
            </button>
          )}
          <ChevronDown
            size={16}
            className={`text-gray-400 transition-transform duration-200 ${isOpen ? "rotate-180 text-red-600" : ""}`}
          />
        </div>
      </div>

      {/* Dropdown Menu */}
      {isOpen && (
        <div className="absolute z-50 mt-1 w-full bg-white shadow-xl max-h-72 rounded-lg border border-gray-200 overflow-hidden animate-in fade-in duration-150">
          {/* Search Input Container */}
          <div className="p-2 border-b border-gray-100 sticky top-0 bg-white z-10">
            <div className="relative group">
              <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
                <Search
                  size={14}
                  className="text-gray-400 group-focus-within:text-red-500 transition-colors"
                />
              </div>
              <input
                ref={inputRef}
                type="text"
                className="block w-full pl-8 pr-3 py-1.5 bg-gray-50 border border-gray-200 rounded-md text-xs text-gray-900 placeholder-gray-400 focus:outline-none focus:border-red-500 focus:ring-1 focus:ring-red-500/20 transition-colors"
                placeholder="Search items..."
                value={searchTerm}
                onChange={(e) => setSearchTerm(e.target.value)}
                onClick={(e) => e.stopPropagation()}
              />
            </div>
          </div>

          {/* Options List */}
          <div className="max-h-56 overflow-auto scrollbar-thin scrollbar-thumb-gray-300 scrollbar-track-transparent">
            {displayOptions.length === 0 ? (
              <div className="py-6 px-4 text-gray-400 text-center italic text-xs">
                Tidak ada hasil untuk "{searchTerm}"
              </div>
            ) : (
              <div className="py-1">
                {displayOptions.map((option) => (
                  <div
                    key={option.id}
                    className={`cursor-pointer select-none relative py-2 pl-3 pr-9 text-xs transition-colors ${
                      value === option.id
                        ? "bg-red-50 text-red-600 font-bold"
                        : "text-gray-700 hover:bg-gray-50 hover:text-gray-900"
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
                    className="w-full py-2.5 px-4 text-center text-red-600 hover:bg-red-50 transition-colors text-xs font-semibold border-t border-gray-100 bg-white"
                    onClick={(e) => {
                      e.stopPropagation();
                      if (!loadingMore) onLoadMore();
                    }}
                    disabled={loadingMore}
                  >
                    {loadingMore ? (
                      <span className="flex items-center justify-center gap-2">
                        <div className="w-3 h-3 border-2 border-red-500 border-t-transparent rounded-full animate-spin"></div>
                        Memuat...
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
