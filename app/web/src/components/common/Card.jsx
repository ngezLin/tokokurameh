import React from "react";

export default function Card({
  children,
  title,
  subtitle,
  footer,
  className = "",
  bodyClassName = "p-5 sm:p-6",
  headerAction,
  delay = 0,
}) {
  return (
    <div
      className={`overflow-hidden rounded-2xl border border-[#e8ecf2] bg-white shadow-[0_1px_2px_rgba(15,23,42,0.04),0_16px_34px_-22px_rgba(15,23,42,0.18)] ${className}`}
    >
      {(title || subtitle || headerAction) && (
        <div className="flex items-center justify-between gap-3 border-b border-[#eef1f6] px-5 py-4 sm:px-6">
          <div className="min-w-0">
            {title && (
              <h3 className="text-[15px] font-bold tracking-tight text-slate-900">
                {title}
              </h3>
            )}
            {subtitle && (
              <p className="mt-0.5 text-xs font-medium text-slate-500">
                {subtitle}
              </p>
            )}
          </div>
          {headerAction && <div className="shrink-0">{headerAction}</div>}
        </div>
      )}

      <div className={bodyClassName}>{children}</div>

      {footer && (
        <div className="border-t border-[#eef1f6] bg-slate-50/70 px-5 py-3 text-xs font-medium text-slate-500 sm:px-6">
          {footer}
        </div>
      )}
    </div>
  );
}
