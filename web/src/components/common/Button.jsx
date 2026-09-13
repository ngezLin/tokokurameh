import { motion } from "framer-motion";
import { Loader2 } from "lucide-react";

const variants = {
  primary:
    "bg-red-600 hover:bg-red-700 text-white shadow-sm focus-visible:ring-red-500",
  success:
    "bg-emerald-600 hover:bg-emerald-700 text-white shadow-sm focus-visible:ring-emerald-500",
  danger:
    "bg-red-600 hover:bg-red-700 text-white shadow-sm focus-visible:ring-red-500",
  warning:
    "bg-amber-500 hover:bg-amber-600 text-white shadow-sm focus-visible:ring-amber-500",
  ghost:
    "bg-white hover:bg-gray-50 text-gray-700 border border-gray-300 shadow-sm focus-visible:ring-gray-400",
  outline:
    "bg-white hover:bg-red-50 text-red-600 border border-red-200 shadow-sm focus-visible:ring-red-500",
  purple:
    "bg-red-600 hover:bg-red-700 text-white shadow-sm focus-visible:ring-red-500",
};

const sizes = {
  sm: "px-3 py-1.5 text-xs rounded-lg",
  md: "px-4 py-2 text-sm rounded-lg",
  lg: "px-5 py-2.5 text-sm rounded-lg",
};

export default function Button({
  children,
  variant = "primary",
  size = "md",
  icon: Icon,
  loading = false,
  disabled = false,
  fullWidth = false,
  className = "",
  ...props
}) {
  const isDisabled = disabled || loading;

  return (
    <motion.button
      whileTap={!isDisabled ? { scale: 0.98 } : undefined}
      disabled={isDisabled}
      className={`
        inline-flex items-center justify-center gap-2 font-semibold
        transition-colors duration-150
        focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-offset-2 focus-visible:ring-offset-white
        ${variants[variant] || variants.primary}
        ${sizes[size] || sizes.md}
        ${isDisabled ? "opacity-50 cursor-not-allowed" : "active:scale-95"}
        ${fullWidth ? "w-full" : ""}
        ${className}
      `}
      {...props}
    >
      {loading ? (
        <Loader2 className="w-4 h-4 animate-spin" />
      ) : Icon ? (
        <Icon className="w-4 h-4" />
      ) : null}
      {children}
    </motion.button>
  );
}
