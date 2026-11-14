export default function Input({
  label,
  icon: Icon,
  type = "text",
  error,
  className = "",
  containerClassName = "",
  ...props
}) {
  return (
    <div className={`space-y-1.5 ${containerClassName}`}>
      {label && (
        <label className="mb-1.5 ml-0.5 block text-xs font-semibold text-slate-600">
          {label}
        </label>
      )}
      <div className="group relative">
        {Icon && (
          <div className="pointer-events-none absolute inset-y-0 left-0 flex items-center pl-3">
            <Icon className="h-4 w-4 text-slate-400 transition-colors group-focus-within:text-red-500" />
          </div>
        )}
        <input
          type={type}
          className={`
            block w-full ${Icon ? "pl-9" : "px-3.5"} pr-3.5 py-2.5 bg-white border
            ${error ? "border-red-400" : "border-[#d8dee8]"}
            rounded-xl text-slate-900 placeholder-slate-400
            focus:outline-none focus:ring-4
            ${error ? "focus:ring-red-500/15 focus:border-red-500" : "focus:ring-red-500/10 focus:border-red-500"}
            transition-all text-sm
            disabled:bg-slate-100 disabled:cursor-not-allowed
            ${className}
          `}
          {...props}
        />
      </div>
      {error && (
        <p className="mt-1 text-xs font-medium text-red-600">{error}</p>
      )}
    </div>
  );
}
