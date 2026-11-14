import React, { useRef } from "react";
import html2canvas from "html2canvas";
import jsPDF from "jspdf";
import { useBluetoothPrinter } from "../../context/BluetoothPrinterContext";
import toast from "react-hot-toast";
import StatusBadge from "../common/StatusBadge";
import { Printer, Download } from "lucide-react";

// StatusBadge is now imported from shared components

export default function ReceiptModal({ isOpen, onClose, transaction }) {
  const componentRef = useRef();

  const { device, printReceipt } = useBluetoothPrinter();

  if (!isOpen || !transaction) return null;

  const items = transaction.items || transaction.Items || [];

  const handlePrintReceipt = async () => {
    if (!device) {
      toast.error("Printer is not connected");
      return;
    }
    try {
      await printReceipt({ transaction, type: "completed" });
    } catch (err) {
      toast.error("Failed to print receipt");
    }
  };

  const handleDownloadPDF = async () => {
    const element = componentRef.current;
    if (!element) return;

    try {
      const canvas = await html2canvas(element, { scale: 2 });
      const imgData = canvas.toDataURL("image/png");

      const pdf = new jsPDF({
        orientation: "portrait",
        unit: "px",
        format: [canvas.width, canvas.height],
      });

      pdf.addImage(imgData, "PNG", 0, 0, canvas.width, canvas.height);
      pdf.save(`receipt-${transaction.id}.pdf`);

      toast.success("PDF downloaded successfully");
    } catch (error) {
      console.error(error);
      toast.error("Failed to generate PDF");
    }
  };

  const itemsTotal = items.reduce(
    (sum, it) => sum + (it.price || 0) * (it.quantity || 0),
    0,
  );

  const date = new Date(
    transaction.created_at || transaction.createdAt || Date.now(),
  );
  const formattedDate = date.toLocaleString("en-US", {
    day: "2-digit",
    month: "short",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
  });

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/50 p-4 backdrop-blur-[2px]">
      <div className="relative max-h-[90vh] w-full max-w-md overflow-y-auto rounded-2xl border border-[#e8ecf2] bg-white p-6 shadow-2xl">
        <button
          onClick={onClose}
          className="absolute right-4 top-4 rounded-lg p-1 text-slate-400 transition-colors hover:bg-slate-100 hover:text-slate-600"
        >
          <svg
            className="w-5 h-5"
            fill="none"
            viewBox="0 0 24 24"
            stroke="currentColor"
          >
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth="2"
              d="M6 18L18 6M6 6l12 12"
            />
          </svg>
        </button>

        <div
          ref={componentRef}
          className="text-xs font-mono text-gray-800 bg-[#fafafa] p-5 rounded-lg border border-dashed border-gray-300"
        >
          <div className="text-center mb-5">
            <h2 className="font-bold text-xl tracking-tight text-gray-900 mb-1 uppercase">
              {transaction.store?.name || transaction.store_name || "TOKOKU RAMEH"}
            </h2>
            <div className="w-10 h-1 bg-red-600 mx-auto rounded mb-2" />
            <p className="text-gray-500 text-[10px] tracking-widest uppercase">
              Official Transaction Receipt
            </p>
          </div>

          <div className="grid grid-cols-2 gap-y-1.5 mb-5 text-xs border-b border-gray-200 pb-3">
            <span className="text-gray-500 uppercase font-semibold">
              Receipt ID
            </span>
            <span className="text-right text-red-600 font-bold">
              #{transaction.id}
            </span>
            <span className="text-gray-500 uppercase font-semibold">Date</span>
            <span className="text-right text-gray-700">{formattedDate}</span>
            <span className="text-gray-500 uppercase font-semibold">Status</span>
            <span className="text-right">
              <StatusBadge status={transaction.status} size="xs" />
            </span>
          </div>

          <div className="space-y-2 mb-5">
            <div className="flex justify-between items-center text-[10px] text-gray-400 font-semibold uppercase tracking-wider">
              <span>Item Description</span>
              <span>Subtotal</span>
            </div>
            <div className="space-y-3">
              {items.length > 0 ? (
                items.map((it, idx) => (
                  <div
                    key={it.item_id || idx}
                    className="flex justify-between items-start gap-4"
                  >
                    <div className="flex-1">
                      <p className="text-gray-900 font-semibold leading-tight">
                        {it.item?.name || "-"}
                      </p>
                      <p className="text-[10px] text-gray-500 mt-0.5">
                        {it.quantity} units x Rp {it.price?.toLocaleString()}
                      </p>
                    </div>
                    <span className="text-gray-700 font-medium shrink-0">
                      Rp {(it.price * it.quantity)?.toLocaleString()}
                    </span>
                  </div>
                ))
              ) : (
                <p className="text-center py-3 text-gray-400 italic">
                  No line items recorded
                </p>
              )}
            </div>
          </div>

          <div className="border-t border-gray-200 pt-3 space-y-1.5 mb-5">
            <div className="flex justify-between text-gray-600">
              <span>Subtotal</span>
              <span>Rp {itemsTotal.toLocaleString()}</span>
            </div>
            {transaction.discount > 0 && (
              <div className="flex justify-between text-red-600">
                <span>Discount</span>
                <span>-Rp {transaction.discount.toLocaleString()}</span>
              </div>
            )}
            <div className="flex justify-between text-gray-900 font-bold text-base pt-1">
              <span>TOTAL DUE</span>
              <span className="text-red-600">
                Rp {transaction.total?.toLocaleString() || 0}
              </span>
            </div>
          </div>

          <div className="grid grid-cols-2 gap-1 text-[10px] text-gray-500 mb-5 font-medium">
            <span>Payment: {transaction.payment_type || "Cash"}</span>
            {transaction.payment && (
              <span className="text-right">
                Paid: Rp {transaction.payment.toLocaleString()}
              </span>
            )}
            {transaction.payment - transaction.total > 0 && (
              <span className="text-right col-span-2">
                Change: Rp{" "}
                {(transaction.payment - transaction.total).toLocaleString()}
              </span>
            )}
          </div>

          <div className="text-center pt-3 border-t border-gray-200">
            <p className="text-[10px] text-gray-400 leading-relaxed uppercase tracking-wider">
              Thank you for your purchase!
              <br />
              Please visit us again!
            </p>
            {/* Free tier branding watermark */}
            {(!transaction?.store?.tier || transaction?.store?.tier === 'free') && (
              <p className="text-[9px] text-gray-300 mt-2 italic tracking-wide">
                Made by TokokuRameh • tokokurameh.com
              </p>
            )}
            {/* Pro/Max tier custom footer */}
            {(transaction?.store?.tier === 'pro' || transaction?.store?.tier === 'max') && transaction?.store?.receipt_footer && (
              <p className="text-[10px] text-gray-500 mt-2">
                {transaction.store.receipt_footer}
              </p>
            )}
          </div>
        </div>

        <div className="mt-6 grid grid-cols-2 gap-3">
          <button
            onClick={handlePrintReceipt}
            disabled={!device}
            className={`flex items-center justify-center gap-2 rounded-xl px-4 py-2.5 text-sm font-semibold transition-all ${
              device
                ? "bg-red-600 text-white shadow-sm shadow-red-600/25 hover:bg-red-700"
                : "cursor-not-allowed bg-slate-100 text-slate-400"
            }`}
          >
            <Printer className="w-4 h-4" />
            Print Receipt
          </button>

          <button
            onClick={handleDownloadPDF}
            className="flex items-center justify-center gap-2 rounded-xl border border-[#dfe4ec] bg-white px-4 py-2.5 text-sm font-semibold text-slate-700 shadow-sm transition-all hover:bg-slate-50"
          >
            <Download className="w-4 h-4" />
            Download PDF
          </button>
        </div>
      </div>
    </div>
  );
}
