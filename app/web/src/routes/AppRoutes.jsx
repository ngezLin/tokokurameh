import { Routes, Route, Navigate, useLocation } from "react-router-dom";
import { AnimatePresence } from "framer-motion";
import PageTransition from "../components/common/PageTransition";
import Layout from "../components/Layout";
import ProtectedRoute from "./ProtectedRoute";

// Pages (4 Core Features)
import Dashboard from "../pages/Dashboard";
import Items from "../pages/Items";
import History from "../pages/History";
import Logs from "../pages/Logs";
import LandingPage from "../pages/LandingPage";
import Subscription from "../pages/Subscription";
import Store3DPage from "../pages/Store3DPage";

// Auth & Errors
import Login from "../pages/Login";
import Unauthorized from "../pages/Unauthorized";
import NotFound from "../pages/NotFound";

export default function AppRoutes() {
  const location = useLocation();

  return (
    <AnimatePresence mode="wait">
      <Routes location={location} key={location.pathname}>
        {/* Public & Auth Routes */}
        <Route
          path="/"
          element={
            <PageTransition>
              <LandingPage />
            </PageTransition>
          }
        />
        <Route
          path="/3d-store"
          element={
            <PageTransition>
              <Store3DPage />
            </PageTransition>
          }
        />
        <Route path="/toko-3d" element={<Navigate to="/3d-store" replace />} />
        <Route
          path="/login"
          element={
            <PageTransition>
              <Login />
            </PageTransition>
          }
        />
        <Route
          path="/unauthorized"
          element={
            <PageTransition>
              <Unauthorized />
            </PageTransition>
          }
        />

        {/* 1. Dashboard */}
        <Route
          path="/dashboard"
          element={
            <ProtectedRoute roles={["owner", "admin"]}>
              <Layout>
                <PageTransition>
                  <Dashboard />
                </PageTransition>
              </Layout>
            </ProtectedRoute>
          }
        />

        {/* 2. Item Edit / Stok Barang */}
        <Route
          path="/items"
          element={
            <ProtectedRoute roles={["admin", "owner"]}>
              <Layout>
                <PageTransition>
                  <Items />
                </PageTransition>
              </Layout>
            </ProtectedRoute>
          }
        />

        {/* 3. Item Audit / Mutasi Stok */}
        <Route
          path="/logs"
          element={
            <ProtectedRoute roles={["admin", "owner"]}>
              <Layout>
                <PageTransition>
                  <Logs />
                </PageTransition>
              </Layout>
            </ProtectedRoute>
          }
        />
        <Route path="/audit" element={<Navigate to="/logs" replace />} />

        {/* 4. History Transaction */}
        <Route
          path="/history"
          element={
            <ProtectedRoute roles={["admin", "owner"]}>
              <Layout>
                <PageTransition>
                  <History />
                </PageTransition>
              </Layout>
            </ProtectedRoute>
          }
        />

        {/* 5. Subscription */}
        <Route
          path="/subscription"
          element={
            <ProtectedRoute roles={["owner"]}>
              <Layout>
                <PageTransition>
                  <Subscription />
                </PageTransition>
              </Layout>
            </ProtectedRoute>
          }
        />

        {/* Deprecated/Removed Route Redirects */}
        <Route path="/cash-sessions" element={<Navigate to="/dashboard" replace />} />
        <Route path="/po-bills" element={<Navigate to="/dashboard" replace />} />
        <Route path="/attendance" element={<Navigate to="/dashboard" replace />} />

        {/* 404 */}
        <Route
          path="*"
          element={
            <PageTransition>
              <NotFound />
            </PageTransition>
          }
        />
      </Routes>
    </AnimatePresence>
  );
}
