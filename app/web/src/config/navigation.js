import {
  LayoutDashboard,
  Box,
  History,
  FileText,
  Crown,
} from "lucide-react";

export const navigationItems = [
  {
    label: "Dashboard",
    path: "/dashboard",
    icon: <LayoutDashboard />,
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
