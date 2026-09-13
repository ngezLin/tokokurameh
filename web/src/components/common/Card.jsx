import React from "react";

export default function Card({
  children,
  title,
  subtitle,
  footer,
  className = "",
  headerAction,
  delay = 0,
}) {
  return (
    <div
      className={`bg-white border border-gray-200 rounded-lg shadow-sm overflow-hidden ${className}`}
    >
      {(title || subtitle || headerAction) && (
        <div className="px-5 py-4 border-b border-gray-100 flex items-center justify-between bg-white">
          <div>
            {title && (
              <h3 className="text-base font-bold text-gray-900">
                {title}
              </h3>
            )}
            {subtitle && (
              <p className="text-xs text-gray-500 mt-0.5 font-medium">{subtitle}</p>
            )}
          </div>
          {headerAction && <div>{headerAction}</div>}
        </div>
      )}

      <div className="p-5">{children}</div>

      {footer && (
        <div className="px-5 py-3 bg-gray-50 border-t border-gray-100 text-gray-600 text-xs font-medium">
          {footer}
        </div>
      )}
    </div>
  );
}
