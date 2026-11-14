"use client";

import { useState } from "react";
import AdminHeader from "./AdminHeader";
import Sidebar from "./Sidebar";

export default function Layout({ children }) {
  const [collapsed, setCollapsed] = useState(false);
  const [mobileOpen, setMobileOpen] = useState(false);

  return (
    <div className="admin-app min-h-screen bg-[#f1f3f7] text-slate-800">
      <Sidebar
        collapsed={collapsed}
        mobileOpen={mobileOpen}
        onClose={() => setMobileOpen(false)}
        onToggleCollapse={() => setCollapsed((value) => !value)}
      />
      <div
        className={`min-h-screen transition-[padding] duration-200 ${
          collapsed ? "md:pl-20" : "md:pl-64"
        }`}
      >
        <AdminHeader onMenuClick={() => setMobileOpen(true)} />
        <main className="w-full">{children}</main>
      </div>
    </div>
  );
}
