import React from "react";
import Modal from "../common/Modal";
import ImportItems from "./ImportItems";

export default function ImportModal({ isOpen, onClose, onImport }) {
  return (
    <Modal isOpen={isOpen} onClose={onClose} title="Import Products from Excel" maxWidth="max-w-md">
      <ImportItems onImport={onImport} />
    </Modal>
  );
}
