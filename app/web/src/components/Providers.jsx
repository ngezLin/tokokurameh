"use client";

import { Toaster } from "react-hot-toast";
import { BluetoothPrinterProvider } from "../context/BluetoothPrinterContext";

export default function Providers({ children }) {
  return (
    <BluetoothPrinterProvider>
      {children}
      <Toaster position="top-right" />
    </BluetoothPrinterProvider>
  );
}
