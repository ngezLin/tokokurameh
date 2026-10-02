import {
  LayoutDashboard,
  Box,
  History,
  FileText,
  Crown,
  Sparkles,
} from "lucide-react";

export const navigationItems = [
  {
    label: "Dashboard",
    path: "/dashboard",
    icon: <LayoutDashboard />,
    roles: ["owner", "admin"],
  },
  {
    label: "Toko 3D",
    path: "/3d-store",
    icon: <Sparkles className="text-yellow-500" />,
    roles: ["owner", "admin"],
  },
  {
    label: "Products",
    path: "/items",
    icon: <Box />,
    roles: ["admin", "owner"],
  },
  {
    label: "Stock Audit",
    path: "/logs",
    icon: <FileText />,
    roles: ["admin", "owner"],
  },
  {
    label: "Transaction History",
    path: "/history",
    icon: <History />,
    roles: ["admin", "owner"],
  },
  {
    label: "Subscription",
    path: "/subscription",
    icon: <Crown />,
    roles: ["owner"],
  },
];
