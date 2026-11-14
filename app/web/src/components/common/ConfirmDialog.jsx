import Modal from "./Modal";
import Button from "./Button";
import { AlertTriangle } from "lucide-react";

export default function ConfirmDialog({
  isOpen,
  onClose,
  onConfirm,
  title = "Confirm",
  message = "Are you sure?",
  confirmText = "Yes, Proceed",
  cancelText = "Cancel",
  variant = "danger",
  loading = false,
}) {
  return (
    <Modal isOpen={isOpen} onClose={onClose} maxWidth="max-w-sm">
      <div className="flex flex-col items-center text-center">
        <div
          className={`mb-3 flex size-12 items-center justify-center rounded-2xl ring-1 ${
            variant === "danger"
              ? "bg-red-50 text-red-600 ring-red-100"
              : "bg-amber-50 text-amber-600 ring-amber-100"
          }`}
        >
          <AlertTriangle className="w-6 h-6" />
        </div>

        <h3 className="mb-1 text-base font-bold text-slate-900">{title}</h3>
        <p className="mb-5 text-sm leading-relaxed text-slate-500">{message}</p>

        <div className="flex w-full gap-2.5">
          <Button
            variant="ghost"
            size="md"
            className="flex-1"
            onClick={onClose}
            disabled={loading}
          >
            {cancelText}
          </Button>
          <Button
            variant={variant === "danger" ? "danger" : "warning"}
            size="md"
            className="flex-1"
            onClick={onConfirm}
            loading={loading}
          >
            {confirmText}
          </Button>
        </div>
      </div>
    </Modal>
  );
}
