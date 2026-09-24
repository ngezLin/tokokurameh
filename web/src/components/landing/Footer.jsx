export default function Footer() {
  return (
    <footer
      className="bg-gray-100 text-gray-600 py-8 border-t border-gray-200"
    >
      <div className="max-w-7xl mx-auto px-6 flex flex-col md:flex-row justify-between items-center gap-4">
        <p className="text-xs text-gray-500">
          © {new Date().getFullYear()} UD. Klampis Depo. Toko Bahan Bangunan Surabaya.
        </p>
        <div className="flex gap-6 text-xs font-semibold">
          <a
            href="https://wa.me/6285100549376"
            className="text-gray-600 hover:text-red-600 transition-colors"
          >
            WhatsApp
          </a>
          <a
            href="https://www.instagram.com/depoklampis/"
            className="text-gray-600 hover:text-red-600 transition-colors"
          >
            Instagram
          </a>
          <a
            href="https://www.tokopedia.com/klampisdepo"
            className="text-gray-600 hover:text-red-600 transition-colors"
          >
            Tokopedia
          </a>
        </div>
      </div>
    </footer>
  );
}
