"use client";

import Subscription from "../../legacy-pages/Subscription";
import ProtectedPage from "../../components/ProtectedPage";

const roles = ["owner"];

export default function SubscriptionPage() {
  return (
    <ProtectedPage roles={roles}>
      <Subscription />
    </ProtectedPage>
  );
}
