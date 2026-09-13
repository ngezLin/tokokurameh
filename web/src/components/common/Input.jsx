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
        <label className="block text-xs font-semibold text-gray-700 ml-0.5 mb-1">
          {label}
        </label>
      )}
      <div className="relative group">
        {Icon && (
          <div className="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
            <Icon className="h-4 w-4 text-gray-400 group-focus-within:text-red-500 transition-colors" />
          </div>
        )}
        <input
          type={type}
          className={`
            block w-full ${Icon ? "pl-9" : "px-3"} pr-3 py-2 bg-white border 
            ${error ? "border-red-400" : "border-gray-300"} 
            rounded-lg text-gray-900 placeholder-gray-400 
            focus:outline-none focus:ring-2 
            ${error ? "focus:ring-red-500/20 focus:border-red-500" : "focus:ring-red-500/20 focus:border-red-500"} 
            transition-colors text-sm
            disabled:bg-gray-100 disabled:cursor-not-allowed
            ${className}
          `}
          {...props}
        />
      </div>
      {error && (
        <p className="text-red-600 text-xs font-medium mt-1">
          {error}
        </p>
      )}
    </div>
  );
}
