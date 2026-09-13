import { SearchX } from "lucide-react";

export default function EmptyState({
  icon: Icon = SearchX,
  title = "Tidak ada data",
  description,
}) {
  return (
    <div className="flex flex-col items-center justify-center py-16 px-6">
      <div className="p-3 bg-gray-50 border border-gray-200 rounded-full mb-3">
        <Icon className="w-8 h-8 text-gray-400" />
      </div>
      <p className="text-gray-700 font-semibold text-sm">{title}</p>
      {description && (
        <p className="text-gray-500 text-xs mt-1 text-center max-w-xs">
          {description}
        </p>
      )}
    </div>
  );
}
