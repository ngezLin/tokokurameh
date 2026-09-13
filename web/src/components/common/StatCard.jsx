import React from "react";
import Card from "./Card";

export default function StatCard({
  label,
  value,
  icon: Icon,
  colorClass = "text-red-600",
  trend,
  className = "",
  delay = 0,
}) {
  return (
    <Card className={`group ${className}`} delay={delay}>
      <div className="flex items-start justify-between">
        <div className="space-y-1">
          <p className="text-xs font-semibold text-gray-500 uppercase tracking-wider">
            {label}
          </p>
          <h2 className="text-2xl font-extrabold text-gray-900 tabular-nums tracking-tight">
            {value}
          </h2>
          {trend && (
            <div
              className={`text-xs font-bold flex items-center gap-1 mt-1 ${trend.positive ? "text-emerald-600" : "text-red-600"}`}
            >
              <span>{trend.positive ? "↑" : "↓"}</span>
              <span>{trend.value}</span>
            </div>
          )}
        </div>
        <div
          className={`p-3 rounded-lg bg-red-50 border border-red-100 transition-colors ${colorClass}`}
        >
          {Icon && <Icon className="w-5 h-5 stroke-[2.5px]" />}
        </div>
      </div>
    </Card>
  );
}
