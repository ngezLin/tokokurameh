import { useState } from "react";
import { NavLink, useNavigate } from "react-router-dom";
import { navigationItems } from "../config/navigation";
import { logout } from "../services/authService";
import {
  Menu,
  LogOut,
  UserCircle,
  ChevronLeft,
  LayoutDashboard,
} from "lucide-react";

export default function Sidebar({ onToggleCollapse }) {
  const navigate = useNavigate();
  const role = localStorage.getItem("role") || "user";
  const [isOpen, setIsOpen] = useState(false);
  const [isCollapsed, setIsCollapsed] = useState(false);

  // 🟢 Toggle collapse & kirim status ke parent (Layout)
  const handleCollapse = () => {
    const nextState = !isCollapsed;
    setIsCollapsed(nextState);
    if (onToggleCollapse) onToggleCollapse(nextState);
  };

  const handleLogout = () => {
    logout();
    navigate("/login");
  };

  const linkClass = ({ isActive }) =>
    `flex items-center gap-3 px-4 py-2.5 rounded-lg transition-colors group relative ${
      isActive
        ? "bg-red-50 text-red-600 font-bold border-l-4 border-red-600 rounded-l-none"
        : "text-gray-600 hover:bg-gray-50 hover:text-gray-900"
    }`;

  return (
    <>
      {/* Toggle button visible on mobile */}
      <button
        onClick={() => setIsOpen(!isOpen)}
        aria-label="Buka menu navigasi"
        className="md:hidden fixed top-4 left-4 z-50 bg-white text-gray-800 p-2.5 rounded-lg border border-gray-200 shadow-md hover:bg-gray-50 transition-all active:scale-95"
      >
        <Menu className="w-5 h-5" />
      </button>

      {/* Overlay (mobile) */}
      {isOpen && (
        <div
          onClick={() => setIsOpen(false)}
          className="fixed inset-0 bg-black/40 z-40 md:hidden"
        />
      )}

      {/* Sidebar */}
      <aside
        className={`fixed top-0 left-0 h-screen z-50 bg-white border-r border-gray-200 flex flex-col transition-all duration-300 shadow-sm
          ${isCollapsed ? "w-20" : "w-64"}
          ${isOpen ? "translate-x-0" : "-translate-x-full"} md:translate-x-0
        `}
      >
        <button
          onClick={() =>
            window.innerWidth >= 768 ? handleCollapse() : setIsOpen(false)
          }
          className="flex items-center justify-center py-6 border-b border-gray-100 group transition-all"
        >
          {isCollapsed ? (
            <div className="w-10 h-10 rounded-lg bg-red-600 flex items-center justify-center shadow-sm">
              <LayoutDashboard className="w-5 h-5 text-white" />
            </div>
          ) : (
            <div className="flex items-center gap-3 px-6 w-full">
              <div className="w-10 h-10 rounded-lg bg-red-600 flex items-center justify-center shadow-sm flex-shrink-0">
                <LayoutDashboard className="w-5 h-5 text-white" />
              </div>
              <div className="flex flex-col items-start overflow-hidden">
                <span className="font-black text-gray-900 text-lg tracking-tight whitespace-nowrap">
                  KLAMPIS DEPO
                </span>
                <span className="text-[10px] font-bold text-red-600 uppercase tracking-[0.2em] leading-none">
                  Warehouse
                </span>
              </div>
              <ChevronLeft className="ml-auto w-4 h-4 text-gray-400 group-hover:text-gray-600 hidden md:block transition-colors" />
            </div>
          )}
        </button>

        {/* Navigation Links */}
        <div className="flex-1 overflow-y-auto py-4 px-3 flex flex-col justify-between scrollbar-hide">
          <div>
            <nav className="space-y-1">
              {navigationItems.map((item) => {
                if (item.roles && !item.roles.includes(role)) return null;
                return (
                  <NavLink key={item.path} to={item.path} className={linkClass}>
                    {({ isActive }) => (
                      <>
                        <div className={`transition-transform duration-150 ${isActive ? "text-red-600" : "text-gray-500 group-hover:text-gray-800"}`}>
                          {item.icon}
                        </div>
                        {!isCollapsed && (
                          <span className="text-sm tracking-wide">{item.label}</span>
                        )}
                      </>
                    )}
                  </NavLink>
                );
              })}
            </nav>
          </div>

          {/* Bottom User Info + Logout */}
          <div className="space-y-3 px-2 pt-4 border-t border-gray-100">
            {role && (
              <div
                className={`flex items-center gap-3 p-2.5 bg-gray-50 border border-gray-200 rounded-lg transition-all ${isCollapsed ? "justify-center px-0 bg-transparent border-transparent" : ""}`}
              >
                <div className="w-8 h-8 rounded-lg bg-red-50 text-red-600 flex items-center justify-center flex-shrink-0 border border-red-100">
                  <UserCircle className="w-5 h-5" />
                </div>
                {!isCollapsed && (
                  <div className="flex flex-col min-w-0">
                    <span className="text-[10px] font-bold text-red-600 uppercase tracking-wider leading-none mb-0.5">
                      {role === "owner" ? "Administrator" : "Warehouse Staff"}
                    </span>
                    <span className="font-bold text-gray-900 truncate text-xs">
                      {role.charAt(0).toUpperCase() + role.slice(1)}
                    </span>
                  </div>
                )}
              </div>
            )}

            <button
              onClick={handleLogout}
              className={`w-full flex items-center gap-2 font-semibold text-xs text-red-600 bg-red-50 hover:bg-red-600 hover:text-white border border-red-200 rounded-lg transition-colors duration-150 ${isCollapsed ? "p-2 justify-center" : "px-3 py-2.5 justify-center"}`}
            >
              <LogOut className="w-4 h-4" />
              {!isCollapsed && "Keluar Akun"}
            </button>
          </div>
        </div>
      </aside>
    </>
  );
}
