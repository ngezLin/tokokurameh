"use client";

import Layout from "./Layout";
import ProtectedRoute from "../routes/ProtectedRoute";

export default function ProtectedPage({ children, roles }) {
  return (
    <ProtectedRoute roles={roles}>
      <Layout>{children}</Layout>
    </ProtectedRoute>
  );
}
