"use client";

import Items from "../../legacy-pages/Items";
import ProtectedPage from "../../components/ProtectedPage";

const roles = ["admin", "owner"];

export default function ItemsPage() {
  return (
    <ProtectedPage roles={roles}>
      <Items />
    </ProtectedPage>
  );
}
