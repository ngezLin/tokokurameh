import { useEffect, useState } from "react";
import { getDashboard } from "../services/dashboard";
import {
  ResponsiveContainer,
  BarChart,
  Bar,
  XAxis,
  YAxis,
  Tooltip,
  Cell,
  PieChart,
  Pie,
  Legend,
} from "recharts";
import { toast } from "react-hot-toast";
import { Skeleton } from "@mui/material";
import { formatCurrency } from "../utils/format";
import {
  TrendingUp,
  Wallet,
  Package,
  AlertCircle,
  CalendarRange,
  Coins,
  BadgeDollarSign,
  LayoutDashboard,
} from "lucide-react";
import StatCard from "../components/common/StatCard";
import Card from "../components/common/Card";

export default function Dashboard() {
  const [data, setData] = useState({
    top_selling_items: [],
    today_profit: 0,
    monthly_profit: 0,
    today_omzet: 0,
    monthly_omzet: 0,
    today_transactions: 0,
    low_stock: 0,
  });

  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchDashboard = async () => {
      try {
        const res = await getDashboard();
        setData({
          ...res,
          top_selling_items: res.top_selling_items || [],
        });
      } catch (err) {
        console.error("Error fetching dashboard:", err);
        toast.error("Gagal mengambil data dashboard");
      } finally {
        setLoading(false);
      }
    };
    fetchDashboard();
  }, []);

  if (loading) {
    return (
      <div className="p-4 sm:p-6 lg:p-10 space-y-10 min-h-screen">
        <div className="flex flex-col gap-2">
          <Skeleton
            variant="text"
            width={240}
            height={48}
            sx={{ bgcolor: "rgba(255,255,255,0.03)", borderRadius: "8px" }}
          />
          <Skeleton
            variant="text"
            width={340}
            height={24}
            sx={{ bgcolor: "rgba(255,255,255,0.03)", borderRadius: "4px" }}
          />
        </div>
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
          {[...Array(6)].map((_, i) => (
            <Skeleton
              key={i}
              variant="rounded"
              height={140}
              sx={{ bgcolor: "rgba(255,255,255,0.03)", borderRadius: "24px" }}
            />
          ))}
        </div>
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-8">
          <Skeleton
            variant="rounded"
            height={440}
            sx={{ bgcolor: "rgba(255,255,255,0.03)", borderRadius: "24px" }}
          />
          <Skeleton
            variant="rounded"
            height={440}
            sx={{ bgcolor: "rgba(255,255,255,0.03)", borderRadius: "24px" }}
          />
        </div>
      </div>
    );
  }

  const COLORS = ["#e60012", "#fa541c", "#fa8c16", "#faad14", "#52c41a"];
  const PIE_COLORS = ["#52c41a", "#e60012"];

  const monthlyCost = Math.max(0, data.monthly_omzet - data.monthly_profit);
  const pieData = [
    { name: "Profit", value: data.monthly_profit },
    { name: "Cost", value: monthlyCost },
  ];

  return (
    <div className="p-4 sm:p-6 lg:p-8 min-h-screen max-w-7xl mx-auto overflow-hidden">
      <div className="mb-8 flex flex-col md:flex-row md:items-center md:justify-between gap-4">
        <div>
          <div className="flex items-center gap-3 mb-1">
            <div className="p-2 rounded-lg bg-red-50 border border-red-100 text-red-600">
              <LayoutDashboard className="w-6 h-6" />
            </div>
            <h1 className="text-2xl sm:text-3xl font-extrabold text-gray-900 tracking-tight">
              Dashboard
            </h1>
          </div>
          <p className="text-gray-500 text-xs sm:text-sm font-medium">
            Ringkasan performa penjualan dan stok toko Klampis Depo hari ini.
          </p>
        </div>
        
        <div className="flex items-center gap-2">
          <div className="px-3 py-1.5 rounded-lg bg-white border border-gray-200 text-xs font-semibold text-gray-700 shadow-sm flex items-center gap-2">
            <span className="w-2 h-2 rounded-full bg-emerald-500 animate-pulse" />
            Data Terkini
          </div>
        </div>
      </div>

      {/* SUMMARY CARDS */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4 sm:gap-5 mb-8">
        <StatCard
          label="Omzet Hari Ini"
          value={formatCurrency(data.today_omzet)}
          icon={Coins}
          colorClass="text-red-600"
        />
        <StatCard
          label="Profit Hari Ini"
          value={formatCurrency(data.today_profit)}
          icon={Wallet}
          colorClass="text-emerald-600"
        />
        <StatCard
          label="Transaksi Hari Ini"
          value={`${data.today_transactions} Trx`}
          icon={TrendingUp}
          colorClass="text-amber-600"
        />
        <StatCard
          label="Omzet Bulan Ini"
          value={formatCurrency(data.monthly_omzet)}
          icon={BadgeDollarSign}
          colorClass="text-red-600"
        />
        <StatCard
          label="Profit Bulan Ini"
          value={formatCurrency(data.monthly_profit)}
          icon={CalendarRange}
          colorClass="text-emerald-600"
        />
        <StatCard
          label="Stok Menipis"
          value={data.low_stock}
          icon={AlertCircle}
          colorClass="text-red-600"
          className={data.low_stock > 0 ? "border-red-200 bg-red-50/40" : ""}
        />
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <Card
          title="Barang Terlaris"
          subtitle="Top 5 items berdasarkan kuantitas penjualan"
        >
          <div className="h-72 w-full mt-4">
            {data.top_selling_items?.length > 0 ? (
              <ResponsiveContainer width="100%" height="100%">
                <BarChart
                  layout="vertical"
                  data={data.top_selling_items}
                  margin={{ top: 0, right: 30, left: 10, bottom: 0 }}
                >
                  <XAxis type="number" hide />
                  <YAxis
                    dataKey="name"
                    type="category"
                    width={110}
                    stroke="#6b7280"
                    fontSize={12}
                    fontWeight={500}
                    tickLine={false}
                    axisLine={false}
                  />
                  <Tooltip
                    cursor={{ fill: "rgba(0, 0, 0, 0.04)" }}
                    contentStyle={{
                      borderRadius: "8px",
                      border: "1px solid #e5e7eb",
                      backgroundColor: "#ffffff",
                      color: "#111827",
                      boxShadow: "0 4px 6px -1px rgba(0, 0, 0, 0.1)",
                      fontSize: "12px",
                      fontWeight: 600,
                      padding: "8px 12px",
                    }}
                    formatter={(value) => [value, "Terjual"]}
                  />
                  <Bar
                    dataKey="quantity"
                    name="Quantity"
                    radius={[0, 4, 4, 0]}
                    barSize={18}
                  >
                    {data.top_selling_items.map((entry, index) => (
                      <Cell
                        key={`cell-${index}`}
                        fill={COLORS[index % COLORS.length]}
                      />
                    ))}
                  </Bar>
                </BarChart>
              </ResponsiveContainer>
            ) : (
              <div className="flex flex-col items-center justify-center h-full text-gray-400 space-y-2">
                <div className="p-3 rounded-full bg-gray-100">
                  <Package className="w-8 h-8 text-gray-400" />
                </div>
                <p className="text-xs font-medium">Belum ada data penjualan tercatat</p>
              </div>
            )}
          </div>
        </Card>

        <Card 
          title="Performa Penjualan" 
          subtitle="Profit vs Biaya (Bulan Ini)" 
        >
          <div className="h-72 w-full mt-4">
            {data.monthly_omzet > 0 ? (
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie
                    data={pieData}
                    cx="50%"
                    cy="45%"
                    innerRadius={55}
                    outerRadius={85}
                    paddingAngle={4}
                    dataKey="value"
                    stroke="#ffffff"
                    strokeWidth={2}
                  >
                    {pieData.map((entry, index) => (
                      <Cell 
                        key={`cell-${index}`} 
                        fill={PIE_COLORS[index % PIE_COLORS.length]} 
                      />
                    ))}
                  </Pie>
                  <Tooltip
                    contentStyle={{
                      borderRadius: "8px",
                      border: "1px solid #e5e7eb",
                      backgroundColor: "#ffffff",
                      color: "#111827",
                      boxShadow: "0 4px 6px -1px rgba(0, 0, 0, 0.1)",
                      fontSize: "12px",
                      fontWeight: 600,
                      padding: "8px 12px",
                    }}
                    formatter={(value) => [formatCurrency(value), ""]}
                  />
                  <Legend 
                    verticalAlign="bottom" 
                    align="center"
                    iconType="circle"
                    formatter={(value) => (
                      <span className="text-gray-700 font-semibold text-xs tracking-wider ml-1">
                        {value}
                      </span>
                    )}
                  />
                </PieChart>
              </ResponsiveContainer>
            ) : (
              <div className="h-full flex flex-col items-center justify-center bg-gray-50 rounded-lg border border-dashed border-gray-200">
                <div className="text-center p-4">
                  <div className="w-12 h-12 rounded-full bg-gray-100 flex items-center justify-center mx-auto mb-2">
                    <TrendingUp className="w-6 h-6 text-gray-400" />
                  </div>
                  <p className="text-gray-700 text-xs font-bold">
                    Grafik Riwayat Menunggu Data
                  </p>
                  <p className="text-gray-500 text-[11px] mt-0.5">
                    Data grafik akan muncul otomatis setelah ada transaksi.
                  </p>
                </div>
              </div>
            )}
          </div>
        </Card>
      </div>
    </div>
  );
}
