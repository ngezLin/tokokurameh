import React from "react";

// Color "tone" drives the icon chip styling. Map legacy colorClass values
// (text-red-600, text-emerald-600, text-amber-600, text-blue-600) to tones so
// existing call-sites keep working without changes.
const toneByClass = (colorClass = "") => {
  if (colorClass.includes("emerald") || colorClass.includes("green"))
    return "emerald";
  if (colorClass.includes("amber")) return "amber";
  if (colorClass.includes("blue")) return "blue";
  return "red";
};

const toneStyles = {
  red: "bg-red-50 text-red-600 ring-red-100",
  emerald: "bg-emerald-50 text-emerald-600 ring-emerald-100",
  amber: "bg-amber-50 text-amber-600 ring-amber-100",
  blue: "bg-blue-50 text-blue-600 ring-blue-100",
};

export default function StatCard({
  label,
  value,
  icon: Icon,
  colorClass = "text-red-600",
  trend,
  className = "",
  delay = 0,
}) {
  const tone = toneByClass(colorClass);

  return (
    <div
      className={`group rounded-2xl border border-[#e8ecf2] bg-white p-5 shadow-[0_1px_2px_rgba(15,23,42,0.04),0_16px_34px_-24px_rgba(15,23,42,0.18)] transition-shadow hover:shadow-[0_1px_2px_rgba(15,23,42,0.04),0_22px_40px_-24px_rgba(15,23,42,0.24)] ${className}`}
    >
      <div className="flex items-start justify-between gap-3">
        <div className="min-w-0 space-y-1.5">
          <p className="truncate text-[11px] font-semibold uppercase tracking-[0.09em] text-slate-500">
            {label}
          </p>
          <h2 className="text-2xl font-extrabold tracking-tight text-slate-900 tabular-nums">
            {value}
          </h2>
          {trend && (
            <div
              className={`mt-1 flex items-center gap-1 text-xs font-bold ${
                trend.positive ? "text-emerald-600" : "text-red-600"
              }`}
            >
              <span>{trend.positive ? "↑" : "↓"}</span>
              <span>{trend.value}</span>
            </div>
          )}
        </div>
        <div
          className={`flex size-11 shrink-0 items-center justify-center rounded-xl ring-1 ${toneStyles[tone]}`}
        >
          {Icon && <Icon className="size-5 stroke-[2.25]" />}
        </div>
      </div>
    </div>
  );
}
