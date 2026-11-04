"use client";

import Dashboard from "../../legacy-pages/Dashboard";
import ProtectedPage from "../../components/ProtectedPage";

const roles = ["owner", "admin"];

export default function DashboardPage() {
  return (
    <ProtectedPage roles={roles}>
      <Dashboard />
    </ProtectedPage>
  );
}
