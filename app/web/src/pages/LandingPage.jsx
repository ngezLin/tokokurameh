import { useEffect, useState } from "react";
import Hero from "../components/landing/Hero";
import ThreeStoreSection from "../components/store3d/ThreeStoreSection";
import Features from "../components/landing/Features";
import ProductList from "../components/landing/ProductList";
import TrustSection from "../components/landing/TrustSection";
import OrderSteps from "../components/landing/OrderSteps";
import FAQSection from "../components/landing/FAQSection";
import MapSection from "../components/landing/MapSection";
import CTASection from "../components/landing/CTASection";
import Footer from "../components/landing/Footer";
import { getPublicItems } from "../services/itemService";

export default function LandingPage() {
  const [publicProducts, setPublicProducts] = useState([]);

  useEffect(() => {
    const fetchPublicData = async () => {
      try {
        const res = await getPublicItems(1, 10);
        if (res && res.data) {
          setPublicProducts(res.data);
        }
      } catch (err) {
        // Fallback gracefully if public endpoint is unavailable or returns 404
      }
    };
    fetchPublicData();
  }, []);

  return (
    <div className="min-h-screen flex flex-col bg-white scroll-smooth">
      <Hero />
      <ThreeStoreSection />
      <TrustSection />
      <Features />
      {publicProducts.length > 0 && <ProductList items={publicProducts} />}
      <OrderSteps />
      <FAQSection />
      <MapSection />
      <CTASection />
      <Footer />
    </div>
  );
}
