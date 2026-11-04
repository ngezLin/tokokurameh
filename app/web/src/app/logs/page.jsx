"use client";

import Logs from "../../legacy-pages/Logs";
import ProtectedPage from "../../components/ProtectedPage";

const roles = ["admin", "owner"];

export default function LogsPage() {
  return (
    <ProtectedPage roles={roles}>
      <Logs />
    </ProtectedPage>
  );
}
