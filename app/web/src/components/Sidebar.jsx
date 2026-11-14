"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { ChevronLeft, LayoutDashboard, LogOut, X } from "lucide-react";
import { navigationItems } from "../config/navigation";
import { logout } from "../services/authService";

export default function Sidebar({
  collapsed,
  mobileOpen,
  onClose,
  onToggleCollapse,
}) {
  const pathname = usePathname();
  const router = useRouter();
  const [role, setRole] = useState(null);

  useEffect(() => {
    setRole(localStorage.getItem("role") || "user");
  }, []);

  const handleLogout = () => {
    logout();
    router.replace("/login");
  };

  return (
    <>
      {mobileOpen && (
        <button
          type="button"
          aria-label="Close navigation"
          onClick={onClose}
          className="fixed inset-0 z-40 bg-slate-900/40 backdrop-blur-[2px] md:hidden"
        />
      )}

      <aside
        aria-label="Main navigation"
        className={`fixed inset-y-0 left-0 z-50 flex w-64 flex-col border-r border-[#e8ecf2] bg-white transition-transform duration-200 md:translate-x-0 ${
          mobileOpen ? "translate-x-0" : "-translate-x-full"
        } ${collapsed ? "md:w-20" : "md:w-64"}`}
      >
        {/* Brand */}
        <div className="flex h-[76px] items-center justify-between border-b border-[#eef1f6] px-4">
          <Link
            href="/dashboard"
            className="flex min-w-0 items-center gap-3"
            onClick={onClose}
          >
            <span className="flex size-10 shrink-0 items-center justify-center rounded-xl bg-red-600 text-white shadow-md shadow-red-600/25">
              <LayoutDashboard aria-hidden="true" className="size-5" />
            </span>
            <span className={`min-w-0 ${collapsed ? "md:hidden" : ""}`}>
              <span className="block truncate text-sm font-extrabold tracking-tight text-slate-900">
                TOKOKU RAMEH
              </span>
              <span className="mt-0.5 block text-[10px] font-semibold uppercase tracking-[0.14em] text-slate-400">
                Klampis Depo
              </span>
            </span>
          </Link>

          <button
            type="button"
            onClick={onClose}
            className="rounded-lg p-2 text-slate-500 hover:bg-slate-100 md:hidden"
            aria-label="Close menu"
          >
            <X className="size-5" />
          </button>
          <button
            type="button"
            onClick={onToggleCollapse}
            className="hidden rounded-lg p-2 text-slate-400 hover:bg-slate-100 hover:text-slate-600 md:inline-flex"
            aria-label={collapsed ? "Expand sidebar" : "Collapse sidebar"}
            title={collapsed ? "Expand sidebar" : "Collapse sidebar"}
          >
            <ChevronLeft
              className={`size-4 transition-transform ${
                collapsed ? "rotate-180" : ""
              }`}
            />
          </button>
        </div>

        {/* Nav */}
        <div className="flex-1 overflow-y-auto px-3 py-5">
          <p
            className={`mb-3 px-3 text-[10px] font-bold uppercase tracking-[0.16em] text-slate-400 ${
              collapsed ? "md:hidden" : ""
            }`}
          >
            Menu
          </p>
          <nav className="space-y-1">
            {navigationItems.map((item) => {
              if (item.roles && !item.roles.includes(role)) return null;

              const isActive =
                pathname === item.path || pathname.startsWith(`${item.path}/`);

              return (
                <Link
                  key={item.path}
                  href={item.path}
                  onClick={onClose}
                  aria-current={isActive ? "page" : undefined}
                  title={collapsed ? item.label : undefined}
                  className={`group flex min-h-11 items-center gap-3 rounded-xl px-3 text-sm font-medium transition-colors ${
                    isActive
                      ? "bg-red-50 font-semibold text-red-700"
                      : "text-slate-600 hover:bg-slate-50 hover:text-slate-900"
                  } ${collapsed ? "md:justify-center md:px-0" : ""}`}
                >
                  <span
                    className={`flex size-5 shrink-0 items-center justify-center ${
                      isActive
                        ? "text-red-600"
                        : "text-slate-400 group-hover:text-slate-600"
                    }`}
                  >
                    {item.icon}
                  </span>
                  <span className={collapsed ? "md:hidden" : ""}>
                    {item.label}
                  </span>
                </Link>
              );
            })}
          </nav>
        </div>

        {/* Footer / user */}
        <div className="border-t border-[#eef1f6] p-3">
          <div
            className={`mb-2 flex items-center gap-3 rounded-xl bg-slate-50 px-3 py-2.5 ${
              collapsed ? "md:justify-center md:px-0" : ""
            }`}
          >
            <span className="flex size-8 shrink-0 items-center justify-center rounded-full bg-red-100 text-xs font-bold uppercase text-red-700">
              {role?.slice(0, 1) || "U"}
            </span>
            <span className={`min-w-0 ${collapsed ? "md:hidden" : ""}`}>
              <span className="block truncate text-xs font-semibold capitalize text-slate-900">
                {role || "User"}
              </span>
              <span className="block text-[10px] text-slate-500">
                {role === "owner" ? "Administrator" : "Warehouse Staff"}
              </span>
            </span>
          </div>
          <button
            type="button"
            onClick={handleLogout}
            className={`flex min-h-10 w-full items-center gap-3 rounded-xl px-3 text-sm font-medium text-red-700 transition-colors hover:bg-red-50 ${
              collapsed ? "md:justify-center md:px-0" : ""
            }`}
          >
            <LogOut aria-hidden="true" className="size-4 shrink-0" />
            <span className={collapsed ? "md:hidden" : ""}>Sign Out</span>
          </button>
        </div>
      </aside>
    </>
  );
}
