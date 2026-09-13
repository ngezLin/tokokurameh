import {
  LayoutDashboard,
  Box,
  History,
  FileText,
} from "lucide-react";

export const navigationItems = [
  {
    label: "Dashboard",
    path: "/dashboard",
    icon: <LayoutDashboard />,
    roles: ["owner", "admin"],
  },
  {
    label: "Edit Barang",
    path: "/items",
    icon: <Box />,
    roles: ["admin", "owner"],
  },
  {
    label: "Audit Stok",
    path: "/logs",
    icon: <FileText />,
    roles: ["admin", "owner"],
  },
  {
    label: "Riwayat Transaksi",
    path: "/history",
    icon: <History />,
    roles: ["admin", "owner"],
  },
];
