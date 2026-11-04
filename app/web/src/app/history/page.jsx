"use client";

import History from "../../legacy-pages/History";
import ProtectedPage from "../../components/ProtectedPage";

const roles = ["admin", "owner"];

export default function HistoryPage() {
  return (
    <ProtectedPage roles={roles}>
      <History />
    </ProtectedPage>
  );
}
