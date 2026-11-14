const styles = {
  completed: "bg-emerald-50 text-emerald-700 border-emerald-200",
  refunded: "bg-red-50 text-red-700 border-red-200",
  pending: "bg-amber-50 text-amber-700 border-amber-200",
  cancelled: "bg-slate-100 text-slate-600 border-slate-200",
  draft: "bg-blue-50 text-blue-700 border-blue-200",
  paid: "bg-emerald-50 text-emerald-700 border-emerald-200",
  present: "bg-emerald-50 text-emerald-700 border-emerald-200",
  sick: "bg-amber-50 text-amber-700 border-amber-200",
  absent: "bg-red-50 text-red-700 border-red-200",
  leave: "bg-blue-50 text-blue-700 border-blue-200",
};

export default function StatusBadge({ status, size = "sm" }) {
  const sizeClass =
    size === "xs" ? "px-2 py-0.5 text-[10px]" : "px-2.5 py-0.5 text-[11px]";

  return (
    <span
      className={`inline-flex items-center rounded-full border font-bold uppercase tracking-wide ${sizeClass} ${
        styles[status] || styles.pending
      }`}
    >
      {status?.charAt(0).toUpperCase() + status?.slice(1)}
    </span>
  );
}
