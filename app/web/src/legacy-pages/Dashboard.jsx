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
        toast.error("Failed to load dashboard data");
      } finally {
        setLoading(false);
      }
    };
    fetchDashboard();
  }, []);

  if (loading) {
    return (
      <div className="mx-auto min-h-screen max-w-7xl space-y-8 p-4 sm:p-6 lg:p-8">
        <div className="flex flex-col gap-2">
          <Skeleton
            variant="text"
            width={240}
            height={48}
            sx={{ bgcolor: "rgba(148,163,184,0.18)", borderRadius: "10px" }}
          />
          <Skeleton
            variant="text"
            width={340}
            height={24}
            sx={{ bgcolor: "rgba(148,163,184,0.12)", borderRadius: "6px" }}
          />
        </div>
        <div className="grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-3">
          {[...Array(6)].map((_, i) => (
            <Skeleton
              key={i}
              variant="rounded"
              height={120}
              sx={{ bgcolor: "rgba(148,163,184,0.14)", borderRadius: "16px" }}
            />
          ))}
        </div>
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
          <Skeleton
            variant="rounded"
            height={420}
            sx={{ bgcolor: "rgba(148,163,184,0.14)", borderRadius: "16px" }}
          />
          <Skeleton
            variant="rounded"
            height={420}
            sx={{ bgcolor: "rgba(148,163,184,0.14)", borderRadius: "16px" }}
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

  const tooltipStyle = {
    borderRadius: "12px",
    border: "1px solid #e8ecf2",
    backgroundColor: "#ffffff",
    color: "#0f172a",
    boxShadow: "0 10px 30px -12px rgba(15,23,42,0.25)",
    fontSize: "12px",
    fontWeight: 600,
    padding: "8px 12px",
  };

  return (
    <div className="mx-auto min-h-screen max-w-7xl overflow-hidden p-4 sm:p-6 lg:p-8">
      <div className="mb-8 flex flex-col gap-4 md:flex-row md:items-center md:justify-between">
        <div>
          <div className="mb-1 flex items-center gap-3">
            <div className="flex size-11 items-center justify-center rounded-xl bg-red-50 text-red-600 ring-1 ring-red-100">
              <LayoutDashboard className="h-5 w-5" />
            </div>
            <h1 className="text-2xl font-extrabold tracking-tight text-slate-900 sm:text-3xl">
              Dashboard
            </h1>
          </div>
          <p className="text-xs font-medium text-slate-500 sm:text-sm">
            Overview of sales performance and store inventory for Tokoku Rameh.
          </p>
        </div>

        <div className="flex items-center gap-2">
          <div className="flex items-center gap-2 rounded-xl border border-[#e8ecf2] bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 shadow-sm">
            <span className="size-2 animate-pulse rounded-full bg-emerald-500" />
            Live Data
          </div>
        </div>
      </div>

      {/* SUMMARY CARDS */}
      <div className="mb-8 grid grid-cols-1 gap-4 sm:grid-cols-2 sm:gap-5 lg:grid-cols-3">
        <StatCard
          label="Today's Revenue"
          value={formatCurrency(data.today_omzet)}
          icon={Coins}
          colorClass="text-red-600"
        />
        <StatCard
          label="Today's Profit"
          value={formatCurrency(data.today_profit)}
          icon={Wallet}
          colorClass="text-emerald-600"
        />
        <StatCard
          label="Today's Transactions"
          value={`${data.today_transactions} Trx`}
          icon={TrendingUp}
          colorClass="text-amber-600"
        />
        <StatCard
          label="Monthly Revenue"
          value={formatCurrency(data.monthly_omzet)}
          icon={BadgeDollarSign}
          colorClass="text-red-600"
        />
        <StatCard
          label="Monthly Profit"
          value={formatCurrency(data.monthly_profit)}
          icon={CalendarRange}
          colorClass="text-emerald-600"
        />
        <StatCard
          label="Low Stock Alerts"
          value={data.low_stock}
          icon={AlertCircle}
          colorClass="text-red-600"
          className={data.low_stock > 0 ? "border-red-200 bg-red-50/40" : ""}
        />
      </div>

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
        <Card
          title="Top Selling Products"
          subtitle="Top 5 items by sales quantity"
        >
          <div className="mt-4 h-72 w-full">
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
                    stroke="#94a3b8"
                    fontSize={12}
                    fontWeight={500}
                    tickLine={false}
                    axisLine={false}
                  />
                  <Tooltip
                    cursor={{ fill: "rgba(15, 23, 42, 0.04)" }}
                    contentStyle={tooltipStyle}
                    formatter={(value) => [value, "Sold"]}
                  />
                  <Bar
                    dataKey="quantity"
                    name="Quantity"
                    radius={[0, 6, 6, 0]}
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
              <div className="flex h-full flex-col items-center justify-center space-y-2 text-slate-400">
                <div className="rounded-2xl bg-slate-100 p-3">
                  <Package className="h-8 w-8 text-slate-400" />
                </div>
                <p className="text-xs font-medium">
                  No sales data recorded yet
                </p>
              </div>
            )}
          </div>
        </Card>

        <Card
          title="Sales Performance"
          subtitle="Profit vs Cost (This Month)"
        >
          <div className="mt-4 h-72 w-full">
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
                    contentStyle={tooltipStyle}
                    formatter={(value) => [formatCurrency(value), ""]}
                  />
                  <Legend
                    verticalAlign="bottom"
                    align="center"
                    iconType="circle"
                    formatter={(value) => (
                      <span className="ml-1 text-xs font-semibold tracking-wider text-slate-700">
                        {value}
                      </span>
                    )}
                  />
                </PieChart>
              </ResponsiveContainer>
            ) : (
              <div className="flex h-full flex-col items-center justify-center rounded-2xl border border-dashed border-[#e2e7ef] bg-slate-50">
                <div className="p-4 text-center">
                  <div className="mx-auto mb-2 flex h-12 w-12 items-center justify-center rounded-2xl bg-slate-100">
                    <TrendingUp className="h-6 w-6 text-slate-400" />
                  </div>
                  <p className="text-xs font-bold text-slate-700">
                    Awaiting Data for Chart
                  </p>
                  <p className="mt-0.5 text-[11px] text-slate-500">
                    Chart data will appear automatically once transactions are
                    made.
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
