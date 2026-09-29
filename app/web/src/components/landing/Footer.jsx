export default function Footer() {
  return (
    <footer
      className="bg-gray-100 text-gray-600 py-8 border-t border-gray-200"
    >
      <div className="max-w-7xl mx-auto px-6 flex flex-col md:flex-row justify-between items-center gap-4">
        <p className="text-xs text-gray-600">
          © {new Date().getFullYear()} UD. Klampis Depo - Tokoku Rameh. Toko Bahan Bangunan Surabaya.
        </p>
        <div className="flex gap-6 text-xs font-semibold">
          <a
            href="https://wa.me/6285100549376"
            target="_blank"
            rel="noopener noreferrer"
            className="text-gray-700 hover:text-red-600 transition-colors py-1.5 focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-red-600 rounded"
          >
            WhatsApp
          </a>
          <a
            href="https://www.instagram.com/depoklampis/"
            target="_blank"
            rel="noopener noreferrer"
            className="text-gray-700 hover:text-red-600 transition-colors py-1.5 focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-red-600 rounded"
          >
            Instagram
          </a>
          <a
            href="https://www.tokopedia.com/klampisdepo"
            target="_blank"
            rel="noopener noreferrer"
            className="text-gray-700 hover:text-red-600 transition-colors py-1.5 focus-visible:outline-none focus-visible:ring-1 focus-visible:ring-red-600 rounded"
          >
            Tokopedia
          </a>
        </div>
      </div>
    </footer>
  );
}
