"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";

export default function ProtectedRoute({ children, roles }) {
  const router = useRouter();
  const [authorized, setAuthorized] = useState(false);

  useEffect(() => {
    const token = localStorage.getItem("token");

    if (!token) {
      router.replace("/login");
      return;
    }

    if (roles) {
      try {
        const payload = JSON.parse(atob(token.split(".")[1]));
        if (!roles.includes(payload.role)) {
          router.replace("/unauthorized");
          return;
        }
      } catch {
        router.replace("/login");
        return;
      }
    }

    setAuthorized(true);
  }, [roles, router]);

  if (!authorized) {
    return (
      <div
        role="status"
        className="flex min-h-[50vh] items-center justify-center text-sm text-gray-600"
      >
        Checking access...
      </div>
    );
  }

  return children;
}
