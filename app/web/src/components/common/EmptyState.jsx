import { SearchX } from "lucide-react";

export default function EmptyState({
  icon: Icon = SearchX,
  title = "No data found",
  description,
}) {
  return (
    <div className="flex flex-col items-center justify-center px-6 py-16">
      <div className="mb-3 flex size-14 items-center justify-center rounded-2xl border border-[#e8ecf2] bg-slate-50">
        <Icon className="size-7 text-slate-400" />
      </div>
      <p className="text-sm font-semibold text-slate-700">{title}</p>
      {description && (
        <p className="mt-1 max-w-xs text-center text-xs text-slate-500">
          {description}
        </p>
      )}
    </div>
  );
}
