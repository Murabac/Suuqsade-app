import { useState } from "react";
import {
  Home,
  Package,
  TrendingUp,
  Bell,
  User,
  Clipboard,
  Copy,
  Check,
  ChevronRight,
  ArrowLeft,
  Star,
  ShoppingBag,
  MapPin,
  Globe,
  MessageCircle,
  Clock,
  Truck,
  CheckCircle2,
  Heart,
  ShoppingCart,
  Plus,
  X,
  Trash2,
} from "lucide-react";

const PURPLE = "#431475";
const PURPLE_SOFT = "#f3eaf9";

type TabId = "home" | "orders" | "trending" | "notifications" | "profile";
type ScreenId =
  | "home"
  | "confirm"
  | "orders"
  | "order-detail-quoted"
  | "order-detail-shipped"
  | "payment"
  | "trending"
  | "notifications"
  | "profile"
  | "multi-order"
  | "cart";

// ── Data ───────────────────────────────────────────────────────────────────────

const statusConfig: Record<string, { label: string; bg: string; text: string }> = {
  submitted: { label: "Submitted", bg: "#f3f4f6", text: "#6b7280" },
  quoted: { label: "Quoted", bg: "#fef3c7", text: "#b45309" },
  payment_pending: { label: "Payment Pending", bg: "#fef3c7", text: "#b45309" },
  payment_confirmed: { label: "Paid", bg: "#ccfbf1", text: "#0f766e" },
  ordered: { label: "Ordered", bg: "#dbeafe", text: "#1d4ed8" },
  shipped: { label: "Shipped", bg: "#dbeafe", text: "#1d4ed8" },
  delivered: { label: "Delivered", bg: "#dcfce7", text: "#15803d" },
};

const baseOrders = [
  {
    id: "SQ-001",
    name: "Floral Midi Dress",
    link: "shein.com/floral-midi-dress-p-123456",
    status: "quoted",
    date: "2 Jul 2025",
    batchId: null as string | null,
    thumb: "https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=80&h=80&fit=crop&auto=format",
  },
  {
    id: "SQ-002",
    name: "Nike Air Max 270",
    link: "amazon.com/nike-air-max-270/dp/B08...",
    status: "shipped",
    date: "28 Jun 2025",
    batchId: null as string | null,
    thumb: "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=80&h=80&fit=crop&auto=format",
  },
  {
    id: "SQ-003",
    name: "Wireless Earbuds Pro",
    link: "amazon.com/wireless-earbuds/dp/B07...",
    status: "delivered",
    date: "20 Jun 2025",
    batchId: null as string | null,
    thumb: "https://images.unsplash.com/photo-1590658165737-15a047b7c35f?w=80&h=80&fit=crop&auto=format",
  },
  {
    id: "SQ-004",
    name: "Oversized Linen Blazer",
    link: "shein.com/oversized-blazer-p-987654",
    status: "submitted",
    date: "3 Jul 2025",
    batchId: null as string | null,
    thumb: null,
  },
];

const trending = [
  { id: 1, name: "Floral Wrap Dress", price: "$18–$24", rating: 4.8, orders: 87, link: "shein.com/floral-wrap-dress-p-111", img: "https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=300&h=360&fit=crop&auto=format" },
  { id: 2, name: "Linen Co-ord Set", price: "$22–$30", rating: 4.6, orders: 54, link: "shein.com/linen-coord-p-222", img: "https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=300&h=360&fit=crop&auto=format" },
  { id: 3, name: "Platform Sneakers", price: "$35–$48", rating: 4.7, orders: 63, link: "amazon.com/platform-sneakers/dp/B09...", img: "https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=300&h=360&fit=crop&auto=format" },
  { id: 4, name: "Mini Shoulder Bag", price: "$15–$20", rating: 4.5, orders: 42, link: "shein.com/mini-bag-p-444", img: "https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=300&h=360&fit=crop&auto=format" },
  { id: 5, name: "Satin Slip Skirt", price: "$12–$18", rating: 4.9, orders: 99, link: "shein.com/satin-skirt-p-555", img: "https://images.unsplash.com/photo-1583496661160-fb5886a0aaaa?w=300&h=360&fit=crop&auto=format" },
  { id: 6, name: "Oversized Blazer", price: "$28–$40", rating: 4.4, orders: 31, link: "shein.com/blazer-p-666", img: "https://images.unsplash.com/photo-1591369822096-ffd140ec948f?w=300&h=360&fit=crop&auto=format" },
];

const notifs = [
  { id: 1, type: "quote", msg: "Your order SQ-001 was quoted — $45 total", time: "2 min ago", unread: true },
  { id: 2, type: "ship", msg: "Your order SQ-002 has been shipped via Daallo Logistics", time: "1 day ago", unread: true },
  { id: 3, type: "confirm", msg: "Payment confirmed for order SQ-003", time: "3 days ago", unread: false },
  { id: 4, type: "deliver", msg: "Order SQ-003 delivered successfully!", time: "5 days ago", unread: false },
  { id: 5, type: "submit", msg: "Order SQ-004 received — calculating your price", time: "6 days ago", unread: false },
];

const platforms = [
  { name: "Amazon", dot: "#FF9900" },
  { name: "Shein", dot: "#111827" },
  { name: "Alibaba", dot: "#FF6A00" },
  { name: "Trendyol TR", dot: "#F27A1A" },
];

// ── Shared components ──────────────────────────────────────────────────────────

function SMarkIcon({ size = 44 }: { size?: number }) {
  const r = Math.round(size * 0.22);
  return (
    <div
      style={{
        width: size,
        height: size,
        backgroundColor: PURPLE,
        borderRadius: r,
        flexShrink: 0,
      }}
      className="flex items-center justify-center"
    >
      <svg
        width={size * 0.52}
        height={size * 0.58}
        viewBox="0 0 22 24"
        fill="none"
      >
        <path
          d="M17.5 5C19.5 5 20.5 6.5 20.5 8.5C20.5 11 18.5 12.5 16 12.5L9 12.5C6 12.5 2.5 14 2.5 17.5C2.5 20.5 4.5 22 7 22"
          stroke="white"
          strokeWidth="4"
          strokeLinecap="round"
          fill="none"
        />
      </svg>
    </div>
  );
}

function StatusPill({ status }: { status: string }) {
  const cfg = statusConfig[status] || statusConfig.submitted;
  return (
    <span
      className="text-[11px] font-semibold px-2.5 py-1 rounded-full whitespace-nowrap"
      style={{ backgroundColor: cfg.bg, color: cfg.text }}
    >
      {cfg.label}
    </span>
  );
}

function StarRow({ rating }: { rating: number }) {
  return (
    <div className="flex items-center gap-1">
      <Star size={11} fill="#f59e0b" stroke="none" />
      <span className="text-[11px] text-gray-400 font-medium">{rating}</span>
    </div>
  );
}

function BackBtn({ onBack }: { onBack: () => void }) {
  return (
    <button
      onClick={onBack}
      className="w-8 h-8 rounded-full flex items-center justify-center flex-shrink-0"
      style={{ backgroundColor: "#f3f4f6" }}
    >
      <ArrowLeft size={16} className="text-gray-600" />
    </button>
  );
}

function PrimaryBtn({
  label,
  onClick,
  disabled,
}: {
  label: string;
  onClick?: () => void;
  disabled?: boolean;
}) {
  return (
    <button
      onClick={onClick}
      disabled={disabled}
      className="w-full py-3.5 rounded-xl text-white text-sm font-semibold transition-opacity"
      style={{ backgroundColor: PURPLE, opacity: disabled ? 0.45 : 1 }}
    >
      {label}
    </button>
  );
}

// ── Bottom nav ─────────────────────────────────────────────────────────────────

function BottomNav({
  active,
  onTab,
  unreadCount,
}: {
  active: TabId;
  onTab: (t: TabId) => void;
  unreadCount: number;
}) {
  const tabs: { id: TabId; label: string; Icon: React.ElementType }[] = [
    { id: "home", label: "Home", Icon: Home },
    { id: "orders", label: "Orders", Icon: Package },
    { id: "trending", label: "Trending", Icon: TrendingUp },
    { id: "notifications", label: "Alerts", Icon: Bell },
    { id: "profile", label: "Profile", Icon: User },
  ];
  return (
    <div className="flex-shrink-0 flex border-t border-gray-100 bg-white pt-2 pb-7 px-1">
      {tabs.map((t) => {
        const isActive = active === t.id;
        return (
          <button
            key={t.id}
            onClick={() => onTab(t.id)}
            className="flex-1 flex flex-col items-center gap-0.5 relative"
            style={{ color: isActive ? PURPLE : "#9ca3af" }}
          >
            <div className="relative">
              <t.Icon size={22} strokeWidth={isActive ? 2.5 : 1.8} />
              {t.id === "notifications" && unreadCount > 0 && (
                <span
                  className="absolute -top-1 -right-1.5 w-4 h-4 rounded-full text-white text-[9px] font-bold flex items-center justify-center"
                  style={{ backgroundColor: PURPLE }}
                >
                  {unreadCount}
                </span>
              )}
            </div>
            <span className="text-[10px] font-semibold">{t.label}</span>
          </button>
        );
      })}
    </div>
  );
}

// ── Screen: Home ───────────────────────────────────────────────────────────────

function HomeScreen({
  onSubmit,
  onTrendingTap,
  cartCount,
  onCartTap,
}: {
  onSubmit: (link: string) => void;
  onTrendingTap: () => void;
  cartCount: number;
  onCartTap: () => void;
}) {
  const [link, setLink] = useState("");
  const [lang, setLang] = useState<"SO" | "EN" | "AR">("EN");
  const hasLink = link.trim().length > 0;

  const paste = async () => {
    try {
      const text = await navigator.clipboard.readText();
      setLink(text);
    } catch {
      setLink("https://www.shein.com/floral-midi-dress-p-123456.html");
    }
  };

  return (
    <div className="flex-1 overflow-y-auto" style={{ scrollbarWidth: "none" }}>
      {/* Header */}
      <div className="flex items-center justify-between px-5 pt-12 pb-3">
        <div className="flex items-center gap-2.5">
          <SMarkIcon size={48} />
          <span
            className="font-extrabold text-base tracking-wide"
            style={{ color: PURPLE }}
          >
            SUUQSADE
          </span>
        </div>
        <div className="flex items-center gap-2">
          {/* Cart icon */}
          <button
            onClick={onCartTap}
            className="relative w-8 h-8 flex items-center justify-center rounded-full"
            style={{ backgroundColor: cartCount > 0 ? PURPLE_SOFT : "transparent" }}
          >
            <ShoppingCart size={18} style={{ color: cartCount > 0 ? PURPLE : "#9ca3af" }} />
            {cartCount > 0 && (
              <span
                className="absolute -top-1 -right-1 w-4 h-4 rounded-full text-white text-[9px] font-bold flex items-center justify-center"
                style={{ backgroundColor: PURPLE }}
              >
                {cartCount}
              </span>
            )}
          </button>
          {/* Language toggle — icon-only compact */}
          <div
            className="flex rounded-lg overflow-hidden border text-[10px] font-bold"
            style={{ borderColor: "#e5e7eb" }}
          >
            {(["SO", "EN", "AR"] as const).map((l) => (
              <button
                key={l}
                onClick={() => setLang(l)}
                className="px-2 py-1 transition-colors"
                style={{
                  backgroundColor: lang === l ? PURPLE : "white",
                  color: lang === l ? "white" : "#9ca3af",
                  minWidth: 26,
                }}
              >
                {l}
              </button>
            ))}
          </div>
        </div>
      </div>

      <div className="px-5 pb-8">
        {/* Hero */}
        <div className="mb-5 mt-1">
          <h1 className="text-[26px] font-extrabold text-gray-900 leading-tight mb-1.5">
            Shop the world,
            <br />
            <span style={{ color: PURPLE }}>delivered to you.</span>
          </h1>
          <p className="text-sm text-gray-400">
            Paste any product link to get a quote in minutes.
          </p>
        </div>

        {/* Link input */}
        <div className="relative mb-3">
          <input
            type="url"
            value={link}
            onChange={(e) => setLink(e.target.value)}
            placeholder="Paste your Shein or Amazon link here"
            className="w-full rounded-xl border bg-gray-50 px-4 py-3.5 pr-12 text-sm text-gray-800 placeholder-gray-400 outline-none transition-colors"
            style={{
              borderColor: hasLink ? PURPLE : "#e5e7eb",
              fontFamily: "inherit",
            }}
          />
          <button
            onClick={paste}
            className="absolute right-3.5 top-1/2 -translate-y-1/2 text-gray-400 hover:text-gray-600"
          >
            <Clipboard size={17} />
          </button>
        </div>
        <PrimaryBtn
          label="Submit Order"
          onClick={hasLink ? () => onSubmit(link) : undefined}
          disabled={!hasLink}
        />

        {/* We deliver from */}
        <div className="mt-5">
          <p className="text-[11px] font-semibold text-gray-400 uppercase tracking-wider mb-2.5">
            We deliver from
          </p>
          <div className="flex gap-2">
            {platforms.map((p) => (
              <div
                key={p.name}
                className="flex-1 flex flex-col items-center gap-1.5 py-2.5 px-1 rounded-xl border"
                style={{ backgroundColor: "#f9fafb", borderColor: "#f0f0f0" }}
              >
                <div
                  className="w-2 h-2 rounded-full"
                  style={{ backgroundColor: p.dot }}
                />
                <span className="text-[10px] font-semibold text-gray-500 text-center leading-tight">
                  {p.name}
                </span>
              </div>
            ))}
          </div>
        </div>

        {/* Empty-state hint */}
        {!hasLink && (
          <div className="mt-8 flex flex-col items-center text-center py-4">
            <div
              className="w-14 h-14 rounded-2xl flex items-center justify-center mb-3"
              style={{ backgroundColor: PURPLE_SOFT }}
            >
              <ShoppingBag size={24} style={{ color: PURPLE }} />
            </div>
            <p className="text-sm font-semibold text-gray-800 mb-1">
              Paste your first link to get started
            </p>
            <p className="text-xs text-gray-400 max-w-[220px] leading-relaxed">
              Copy a product link from Shein, Amazon, Alibaba, or Trendyol
            </p>
          </div>
        )}

        {/* Trending strip */}
        <div className="mt-8">
          <div className="flex items-center justify-between mb-3">
            <p className="text-sm font-bold text-gray-900">Trending this week</p>
            <button
              onClick={onTrendingTap}
              className="text-xs font-semibold"
              style={{ color: PURPLE }}
            >
              See all
            </button>
          </div>
          <div
            className="flex gap-3 overflow-x-auto pb-1 -mx-5 px-5"
            style={{ scrollbarWidth: "none" }}
          >
            {trending.slice(0, 4).map((p) => (
              <div
                key={p.id}
                onClick={onTrendingTap}
                className="flex-shrink-0 w-36 rounded-xl overflow-hidden border cursor-pointer"
                style={{ borderColor: "#f0f0f0" }}
              >
                <div className="w-full h-36 bg-gray-100 overflow-hidden">
                  <img src={p.img} alt={p.name} className="w-full h-full object-cover" />
                </div>
                <div className="p-2.5">
                  <p className="text-[11px] font-semibold text-gray-900 leading-snug line-clamp-2 mb-1">
                    {p.name}
                  </p>
                  <p className="text-[11px] font-bold mb-1" style={{ color: PURPLE }}>
                    {p.price}
                  </p>
                  <StarRow rating={p.rating} />
                </div>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}

// ── Dialog: Order confirmation bottom sheet ────────────────────────────────────

function OrderDialog({
  onYes,
  onNo,
  onDismiss,
}: {
  onYes: () => void;
  onNo: () => void;
  onDismiss: () => void;
}) {
  return (
    <div
      className="absolute inset-0 z-50 flex flex-col justify-end"
      style={{ backgroundColor: "rgba(0,0,0,0.45)" }}
      onClick={onDismiss}
    >
      <div
        className="rounded-t-3xl bg-white px-6 pt-5 pb-10"
        onClick={(e) => e.stopPropagation()}
      >
        {/* Drag handle */}
        <div className="w-10 h-1 rounded-full bg-gray-200 mx-auto mb-5" />
        <div
          className="w-12 h-12 rounded-2xl flex items-center justify-center mx-auto mb-4"
          style={{ backgroundColor: PURPLE_SOFT }}
        >
          <ShoppingBag size={22} style={{ color: PURPLE }} />
        </div>
        <h2 className="text-lg font-extrabold text-gray-900 text-center mb-1.5">
          Is this your only order?
        </h2>
        <p className="text-sm text-gray-400 text-center mb-7 leading-relaxed">
          You can submit multiple links together and we'll track them as a batch.
        </p>
        <div className="flex flex-col gap-3">
          <PrimaryBtn label="Yes, just this one" onClick={onYes} />
          <button
            onClick={onNo}
            className="w-full py-3.5 rounded-xl text-sm font-semibold border-2 transition-colors"
            style={{ borderColor: PURPLE, color: PURPLE, backgroundColor: "white" }}
          >
            No, I have more links
          </button>
        </div>
      </div>
    </div>
  );
}

// ── Screen: Confirm ────────────────────────────────────────────────────────────

function ConfirmScreen({ onView }: { onView: () => void }) {
  return (
    <div className="flex-1 flex flex-col items-center justify-center px-8 text-center">
      <div
        className="w-24 h-24 rounded-full flex items-center justify-center mb-6"
        style={{ backgroundColor: PURPLE_SOFT }}
      >
        <CheckCircle2 size={44} style={{ color: PURPLE }} strokeWidth={1.5} />
      </div>
      <h1 className="text-2xl font-extrabold text-gray-900 mb-2">Order received</h1>
      <p className="text-sm text-gray-400 leading-relaxed mb-10 max-w-[260px]">
        {"We're calculating your total. You'll get a notification soon."}
      </p>
      <PrimaryBtn label="View order" onClick={onView} />
    </div>
  );
}

// ── Screen: Multi-order ────────────────────────────────────────────────────────

interface LinkItem {
  id: string;
  url: string;
}

function MultiOrderScreen({
  initialLink,
  onSubmitAll,
  onBack,
}: {
  initialLink: string;
  onSubmitAll: (links: LinkItem[]) => void;
  onBack: () => void;
}) {
  const [links, setLinks] = useState<LinkItem[]>([
    { id: "1", url: initialLink },
  ]);
  const [inputVal, setInputVal] = useState("");

  const addLink = () => {
    const trimmed = inputVal.trim();
    if (!trimmed) return;
    setLinks((prev) => [...prev, { id: Date.now().toString(), url: trimmed }]);
    setInputVal("");
  };

  const removeLink = (id: string) => {
    setLinks((prev) => prev.filter((l) => l.id !== id));
  };

  const paste = async () => {
    try {
      const text = await navigator.clipboard.readText();
      setInputVal(text);
    } catch {
      setInputVal("https://www.amazon.com/example-product/dp/B0ABCDE123");
    }
  };

  const count = links.length;

  return (
    <div className="flex-1 flex flex-col overflow-hidden">
      {/* Header */}
      <div className="px-5 pt-12 pb-4 flex-shrink-0">
        <div className="flex items-center gap-3 mb-4">
          <BackBtn onBack={onBack} />
          <div>
            <h1 className="text-base font-bold text-gray-900">Your order batch</h1>
            <p className="text-[11px] text-gray-400">Add all links, then submit together</p>
          </div>
        </div>

        {/* Live counter */}
        <div
          className="flex items-center justify-between px-4 py-2.5 rounded-xl"
          style={{ backgroundColor: PURPLE_SOFT }}
        >
          <div className="flex items-center gap-2">
            <div
              className="w-5 h-5 rounded-full flex items-center justify-center"
              style={{ backgroundColor: PURPLE }}
            >
              <Package size={11} color="white" />
            </div>
            <span className="text-sm font-bold" style={{ color: PURPLE }}>
              {count} {count === 1 ? "item" : "items"} added
            </span>
          </div>
          <span className="text-[11px] text-gray-400 font-medium">Batch order</span>
        </div>
      </div>

      {/* Scrollable link list */}
      <div
        className="flex-1 overflow-y-auto px-5 pb-4"
        style={{ scrollbarWidth: "none" }}
      >
        <div className="flex flex-col gap-2 mb-4">
          {links.map((l, i) => (
            <div
              key={l.id}
              className="flex items-center gap-3 p-3.5 rounded-xl border"
              style={{ borderColor: "#f0f0f0", backgroundColor: "white" }}
            >
              <div
                className="w-7 h-7 rounded-lg flex items-center justify-center flex-shrink-0"
                style={{ backgroundColor: PURPLE_SOFT }}
              >
                <span
                  className="text-[10px] font-bold"
                  style={{ color: PURPLE }}
                >
                  {i + 1}
                </span>
              </div>
              <p className="flex-1 text-xs text-gray-700 font-medium truncate min-w-0">
                {l.url}
              </p>
              <button
                onClick={() => removeLink(l.id)}
                className="w-6 h-6 rounded-full bg-gray-100 flex items-center justify-center flex-shrink-0"
              >
                <X size={12} className="text-gray-400" />
              </button>
            </div>
          ))}
        </div>

        {/* Add link input */}
        <div
          className="p-3.5 rounded-xl border"
          style={{ borderColor: "#f0f0f0", borderStyle: "dashed" }}
        >
          <p className="text-[11px] font-semibold text-gray-400 mb-2">Add another link</p>
          <div className="flex gap-2">
            <div className="relative flex-1">
              <input
                type="url"
                value={inputVal}
                onChange={(e) => setInputVal(e.target.value)}
                onKeyDown={(e) => e.key === "Enter" && addLink()}
                placeholder="Paste a product link"
                className="w-full rounded-lg border bg-gray-50 px-3 py-2.5 pr-9 text-xs text-gray-800 placeholder-gray-400 outline-none"
                style={{ borderColor: "#e5e7eb", fontFamily: "inherit" }}
              />
              <button
                onClick={paste}
                className="absolute right-2.5 top-1/2 -translate-y-1/2 text-gray-400"
              >
                <Clipboard size={14} />
              </button>
            </div>
            <button
              onClick={addLink}
              disabled={!inputVal.trim()}
              className="flex items-center gap-1.5 px-3 py-2.5 rounded-lg text-xs font-semibold text-white flex-shrink-0 transition-opacity"
              style={{ backgroundColor: PURPLE, opacity: inputVal.trim() ? 1 : 0.45 }}
            >
              <Plus size={13} />
              Add
            </button>
          </div>
        </div>
      </div>

      {/* Submit footer */}
      <div className="flex-shrink-0 px-5 pb-4 pt-2 border-t border-gray-100 bg-white">
        <PrimaryBtn
          label={`Submit all ${count} ${count === 1 ? "order" : "orders"}`}
          onClick={count > 0 ? () => onSubmitAll(links) : undefined}
          disabled={count === 0}
        />
      </div>
    </div>
  );
}

// ── Screen: My Orders ──────────────────────────────────────────────────────────

interface Order {
  id: string;
  name: string;
  link: string;
  status: string;
  date: string;
  batchId: string | null;
  thumb: string | null;
}

function OrdersScreen({
  orders,
  onOrderTap,
  onShippedTap,
}: {
  orders: Order[];
  onOrderTap: () => void;
  onShippedTap: () => void;
}) {
  const [filter, setFilter] = useState<"all" | "active" | "delivered">("all");
  const activeStatuses = ["submitted", "quoted", "payment_pending", "payment_confirmed", "ordered", "shipped"];

  const filtered = orders.filter((o) => {
    if (filter === "all") return true;
    if (filter === "active") return activeStatuses.includes(o.status);
    return o.status === "delivered";
  });

  // Group batch orders visually
  const batchGroups = new Set(filtered.filter((o) => o.batchId).map((o) => o.batchId));

  return (
    <div className="flex-1 overflow-y-auto" style={{ scrollbarWidth: "none" }}>
      <div className="px-5 pt-12 pb-8">
        <h1 className="text-xl font-extrabold text-gray-900 mb-4">My Orders</h1>

        <div className="flex gap-2 mb-5">
          {(["all", "active", "delivered"] as const).map((f) => (
            <button
              key={f}
              onClick={() => setFilter(f)}
              className="px-4 py-1.5 rounded-full text-xs font-semibold capitalize transition-colors"
              style={{
                backgroundColor: filter === f ? PURPLE : "#f3f4f6",
                color: filter === f ? "white" : "#6b7280",
              }}
            >
              {f}
            </button>
          ))}
        </div>

        {filtered.length === 0 ? (
          <div className="flex flex-col items-center justify-center py-20 text-center">
            <div className="w-16 h-16 rounded-2xl bg-gray-100 flex items-center justify-center mb-4">
              <ShoppingBag size={26} className="text-gray-300" />
            </div>
            <p className="text-sm font-semibold text-gray-800 mb-1">No orders here</p>
            <p className="text-xs text-gray-400">
              {filter === "delivered" ? "Delivered orders will appear here" : "Your orders will appear here"}
            </p>
          </div>
        ) : (
          <div className="flex flex-col gap-2.5">
            {/* Render batch groups with visual grouping */}
            {Array.from(batchGroups).map((bid) => {
              const batch = filtered.filter((o) => o.batchId === bid);
              return (
                <div
                  key={bid}
                  className="rounded-xl overflow-hidden border-2"
                  style={{ borderColor: PURPLE_SOFT }}
                >
                  <div
                    className="flex items-center gap-1.5 px-3 py-2"
                    style={{ backgroundColor: PURPLE_SOFT }}
                  >
                    <Package size={11} style={{ color: PURPLE }} />
                    <span className="text-[10px] font-bold" style={{ color: PURPLE }}>
                      Submitted together · {batch.length} items
                    </span>
                  </div>
                  <div className="flex flex-col divide-y" style={{ divideColor: "#f3f4f6" }}>
                    {batch.map((o) => (
                      <OrderCard
                        key={o.id}
                        order={o}
                        onClick={o.status === "shipped" ? onShippedTap : onOrderTap}
                        inBatch
                      />
                    ))}
                  </div>
                </div>
              );
            })}
            {/* Solo orders */}
            {filtered.filter((o) => !o.batchId).map((o) => (
              <OrderCard
                key={o.id}
                order={o}
                onClick={o.status === "shipped" ? onShippedTap : onOrderTap}
                inBatch={false}
              />
            ))}
          </div>
        )}
      </div>
    </div>
  );
}

function OrderCard({
  order: o,
  onClick,
  inBatch,
}: {
  order: Order;
  onClick: () => void;
  inBatch: boolean;
}) {
  return (
    <div
      onClick={onClick}
      className="flex items-center gap-3 p-3.5 cursor-pointer bg-white"
      style={{ borderRadius: inBatch ? 0 : 12, border: inBatch ? "none" : "1px solid #f0f0f0" }}
    >
      <div className="w-12 h-12 rounded-xl overflow-hidden bg-gray-100 flex-shrink-0">
        {o.thumb ? (
          <img src={o.thumb} alt={o.name} className="w-full h-full object-cover" />
        ) : (
          <div className="w-full h-full flex items-center justify-center">
            <ShoppingBag size={20} className="text-gray-300" />
          </div>
        )}
      </div>
      <div className="flex-1 min-w-0">
        <p className="text-sm font-semibold text-gray-900 truncate">{o.name}</p>
        <p className="text-[11px] text-gray-400 truncate mt-0.5">{o.link}</p>
        <p className="text-[11px] text-gray-400 mt-0.5">{o.date}</p>
      </div>
      <div className="flex flex-col items-end gap-1.5">
        <StatusPill status={o.status} />
        <ChevronRight size={14} className="text-gray-300" />
      </div>
    </div>
  );
}

// ── Status timeline (shared) ───────────────────────────────────────────────────

const orderSteps = [
  { key: "submitted", label: "Order Submitted" },
  { key: "quoted", label: "Price Quoted" },
  { key: "payment_pending", label: "Payment Pending" },
  { key: "payment_confirmed", label: "Payment Confirmed" },
  { key: "ordered", label: "Ordered from Store" },
  { key: "shipped", label: "Shipped" },
  { key: "delivered", label: "Delivered" },
];

function StatusTimeline({ currentStep, note }: { currentStep: number; note?: string }) {
  return (
    <div className="p-4 rounded-xl border mb-4" style={{ borderColor: "#f0f0f0" }}>
      <p className="text-sm font-bold text-gray-900 mb-4">Order Progress</p>
      {orderSteps.map((step, i) => {
        const done = i <= currentStep;
        const active = i === currentStep;
        return (
          <div key={step.key} className="flex gap-3">
            <div className="flex flex-col items-center">
              <div
                className="w-5 h-5 rounded-full flex items-center justify-center flex-shrink-0"
                style={{ backgroundColor: done ? PURPLE : "#f3f4f6" }}
              >
                {done ? (
                  <Check size={10} color="white" strokeWidth={3} />
                ) : (
                  <div className="w-1.5 h-1.5 rounded-full bg-gray-300" />
                )}
              </div>
              {i < orderSteps.length - 1 && (
                <div
                  className="w-px my-1"
                  style={{
                    backgroundColor: done && i < currentStep ? PURPLE : "#e5e7eb",
                    height: 18,
                  }}
                />
              )}
            </div>
            <div className="pb-3.5">
              <p
                className="text-xs font-semibold"
                style={{ color: done ? (active ? PURPLE : "#374151") : "#9ca3af" }}
              >
                {step.label}
              </p>
              {active && note && (
                <p className="text-[11px] text-gray-400 mt-0.5">{note}</p>
              )}
            </div>
          </div>
        );
      })}
    </div>
  );
}

// ── Screen: Order Detail (Quoted) ──────────────────────────────────────────────

function OrderDetailQuoted({ onPay, onBack }: { onPay: () => void; onBack: () => void }) {
  return (
    <div className="flex-1 overflow-y-auto" style={{ scrollbarWidth: "none" }}>
      <div className="px-5 pt-12 pb-8">
        <div className="flex items-center gap-3 mb-5">
          <BackBtn onBack={onBack} />
          <div className="flex-1 min-w-0">
            <p className="text-[11px] text-gray-400">Order #SQ-001</p>
            <h1 className="text-base font-bold text-gray-900 truncate">Floral Midi Dress</h1>
          </div>
          <StatusPill status="quoted" />
        </div>
        <div className="w-full h-44 rounded-xl overflow-hidden bg-gray-100 mb-4">
          <img
            src="https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=400&h=200&fit=crop&auto=format"
            alt="Floral Midi Dress"
            className="w-full h-full object-cover"
          />
        </div>
        <StatusTimeline currentStep={1} note="Price calculated — review breakdown below" />
        <div className="p-4 rounded-xl border mb-4" style={{ borderColor: "#f0f0f0" }}>
          <p className="text-sm font-bold text-gray-900 mb-3">Price Breakdown</p>
          <div className="flex flex-col gap-2.5">
            {[
              { label: "Item cost", value: "$22.00" },
              { label: "Service fee", value: "$8.00" },
              { label: "Shipping & customs", value: "$15.00" },
            ].map((row) => (
              <div key={row.label} className="flex justify-between text-sm">
                <span className="text-gray-500">{row.label}</span>
                <span className="text-gray-800 font-medium">{row.value}</span>
              </div>
            ))}
            <div className="border-t pt-2.5 flex justify-between" style={{ borderColor: "#f0f0f0" }}>
              <span className="text-sm font-bold text-gray-900">Total</span>
              <span className="text-lg font-extrabold" style={{ color: PURPLE }}>$45.00</span>
            </div>
          </div>
        </div>
        <PrimaryBtn label="Pay now" onClick={onPay} />
      </div>
    </div>
  );
}

// ── Screen: Order Detail (Shipped) ─────────────────────────────────────────────

function OrderDetailShipped({ onBack }: { onBack: () => void }) {
  return (
    <div className="flex-1 overflow-y-auto" style={{ scrollbarWidth: "none" }}>
      <div className="px-5 pt-12 pb-8">
        <div className="flex items-center gap-3 mb-5">
          <BackBtn onBack={onBack} />
          <div className="flex-1 min-w-0">
            <p className="text-[11px] text-gray-400">Order #SQ-002</p>
            <h1 className="text-base font-bold text-gray-900 truncate">Nike Air Max 270</h1>
          </div>
          <StatusPill status="shipped" />
        </div>
        <div className="w-full h-44 rounded-xl overflow-hidden bg-gray-100 mb-4">
          <img
            src="https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400&h=200&fit=crop&auto=format"
            alt="Nike Air Max 270"
            className="w-full h-full object-cover"
          />
        </div>
        <StatusTimeline currentStep={5} note="Your package is on its way" />
        <div className="p-4 rounded-xl border mb-3" style={{ borderColor: "#f0f0f0" }}>
          <p className="text-sm font-bold text-gray-900 mb-3">Courier Info</p>
          <div className="flex flex-col gap-3">
            {[
              { Icon: Truck, label: "Courier", value: "Daallo Logistics" },
              { Icon: Package, label: "Tracking", value: "DL-882-4521" },
              { Icon: Clock, label: "Est. delivery", value: "July 8–10" },
            ].map(({ Icon, label, value }) => (
              <div key={label} className="flex items-center gap-2 text-sm">
                <Icon size={14} className="text-gray-400 flex-shrink-0" />
                <span className="text-gray-400">{label}</span>
                <span className="ml-auto font-semibold text-gray-900">{value}</span>
              </div>
            ))}
          </div>
        </div>
        <div className="p-4 rounded-xl border" style={{ borderColor: "#f0f0f0" }}>
          <p className="text-sm font-bold text-gray-900 mb-3">Delivery Address</p>
          <div className="flex gap-2.5">
            <MapPin size={14} className="text-gray-400 mt-0.5 flex-shrink-0" />
            <div>
              <p className="text-sm font-semibold text-gray-900">Amina Hassan</p>
              <p className="text-xs text-gray-400 mt-0.5">Jigjiga Yar, Near Coca-Cola Roundabout</p>
              <p className="text-xs text-gray-400">Hargeisa, Somaliland</p>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

// ── Screen: Payment ────────────────────────────────────────────────────────────

function PaymentScreen({ onPaid, onBack }: { onPaid: () => void; onBack: () => void }) {
  const [copiedNum, setCopiedNum] = useState(false);
  const [copiedUssd, setCopiedUssd] = useState(false);
  const merchantNum = "252634512345";
  const ussd = `*883*${merchantNum}*4500#`;

  const copy = (text: string, which: "num" | "ussd") => {
    navigator.clipboard.writeText(text).catch(() => {});
    if (which === "num") { setCopiedNum(true); setTimeout(() => setCopiedNum(false), 2000); }
    else { setCopiedUssd(true); setTimeout(() => setCopiedUssd(false), 2000); }
  };

  return (
    <div className="flex-1 overflow-y-auto" style={{ scrollbarWidth: "none" }}>
      <div className="px-5 pt-12 pb-8">
        <div className="flex items-center gap-3 mb-8">
          <BackBtn onBack={onBack} />
          <h1 className="text-base font-bold text-gray-900">Complete Payment</h1>
        </div>
        <div className="text-center mb-8">
          <p className="text-xs font-semibold text-gray-400 uppercase tracking-widest mb-2">Amount to send</p>
          <p className="text-5xl font-extrabold" style={{ color: PURPLE }}>$45.00</p>
          <p className="text-sm text-gray-400 mt-1.5">≈ 25,740 SOS</p>
        </div>
        <div className="p-4 rounded-xl border mb-3" style={{ borderColor: "#f0f0f0" }}>
          <p className="text-[11px] font-semibold text-gray-400 uppercase tracking-wider mb-2">Merchant number</p>
          <div className="flex items-center justify-between">
            <p className="text-base font-bold text-gray-900 tracking-wider">{merchantNum}</p>
            <button
              onClick={() => copy(merchantNum, "num")}
              className="flex items-center gap-1.5 text-xs font-semibold px-3 py-1.5 rounded-lg"
              style={{ backgroundColor: PURPLE_SOFT, color: PURPLE }}
            >
              {copiedNum ? <Check size={12} /> : <Copy size={12} />}
              {copiedNum ? "Copied!" : "Copy"}
            </button>
          </div>
        </div>
        <div className="p-4 rounded-xl border mb-5" style={{ borderColor: "#f0f0f0" }}>
          <p className="text-[11px] font-semibold text-gray-400 uppercase tracking-wider mb-2">USSD dial string</p>
          <div className="flex items-center justify-between gap-3">
            <p className="text-base font-bold text-gray-900" style={{ fontFamily: "monospace" }}>{ussd}</p>
            <button
              onClick={() => copy(ussd, "ussd")}
              className="flex items-center gap-1.5 text-xs font-semibold px-3 py-1.5 rounded-lg flex-shrink-0"
              style={{ backgroundColor: PURPLE_SOFT, color: PURPLE }}
            >
              {copiedUssd ? <Check size={12} /> : <Copy size={12} />}
              {copiedUssd ? "Copied!" : "Copy"}
            </button>
          </div>
        </div>
        <div className="p-4 rounded-xl mb-6" style={{ backgroundColor: PURPLE_SOFT }}>
          <p className="text-xs text-gray-700 leading-relaxed">
            Dial the USSD code above on your phone using{" "}
            <strong style={{ color: PURPLE }}>ZAAD</strong> or{" "}
            <strong style={{ color: PURPLE }}>eDahab</strong> to complete your payment.
            Make sure to send the exact amount shown.
          </p>
        </div>
        <PrimaryBtn label="I've sent the payment" onClick={onPaid} />
        <p className="text-xs text-center text-gray-400 mt-3">{"We'll confirm within a few minutes and notify you"}</p>
      </div>
    </div>
  );
}

// ── Screen: Trending ───────────────────────────────────────────────────────────

function TrendingScreen({
  cartItems,
  onToggleCart,
  onCartTap,
  onHome,
}: {
  cartItems: Set<number>;
  onToggleCart: (id: number) => void;
  onCartTap: () => void;
  onHome: () => void;
}) {
  const [selected, setSelected] = useState<(typeof trending)[0] | null>(null);
  const cartCount = cartItems.size;

  if (selected) {
    const inCart = cartItems.has(selected.id);
    return (
      <div className="flex-1 overflow-y-auto" style={{ scrollbarWidth: "none" }}>
        <div className="relative">
          <div className="w-full h-72 bg-gray-100">
            <img src={selected.img} alt={selected.name} className="w-full h-full object-cover" />
            <div className="absolute inset-0 bg-gradient-to-t from-black/30 to-transparent" />
          </div>
          <button
            onClick={() => setSelected(null)}
            className="absolute top-12 left-4 w-9 h-9 rounded-full bg-white/90 flex items-center justify-center"
          >
            <ArrowLeft size={16} className="text-gray-800" />
          </button>
          <button
            onClick={() => onToggleCart(selected.id)}
            className="absolute top-12 right-4 w-9 h-9 rounded-full flex items-center justify-center"
            style={{ backgroundColor: inCart ? PURPLE : "white" }}
          >
            <Heart
              size={17}
              fill={inCart ? "white" : "none"}
              stroke={inCart ? "white" : "#9ca3af"}
            />
          </button>
        </div>
        <div className="px-5 py-5">
          <div className="flex items-start justify-between mb-1">
            <h1 className="text-xl font-extrabold text-gray-900 flex-1 pr-4">{selected.name}</h1>
            <StarRow rating={selected.rating} />
          </div>
          <p className="text-lg font-bold mb-1" style={{ color: PURPLE }}>{selected.price}</p>
          <p className="text-sm text-gray-400 mb-6">{selected.orders} people ordered this</p>
          <p className="text-sm text-gray-500 leading-relaxed mb-6">
            This trending item is available from multiple platforms. Paste the product link
            in the Home tab, or order directly from your cart.
          </p>
          <div className="flex gap-3">
            <button
              onClick={() => onToggleCart(selected.id)}
              className="flex-1 py-3.5 rounded-xl text-sm font-semibold border-2 flex items-center justify-center gap-2 transition-colors"
              style={{ borderColor: PURPLE, color: inCart ? "white" : PURPLE, backgroundColor: inCart ? PURPLE : "white" }}
            >
              <Heart size={15} fill={inCart ? "white" : "none"} />
              {inCart ? "Saved" : "Save to cart"}
            </button>
            <PrimaryBtn label="Order similar" onClick={onHome} />
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="flex-1 overflow-y-auto" style={{ scrollbarWidth: "none" }}>
      <div className="px-5 pt-12 pb-8">
        {/* Header */}
        <div className="flex items-center justify-between mb-1">
          <h1 className="text-xl font-extrabold text-gray-900">Trending</h1>
          <button
            onClick={onCartTap}
            className="relative w-9 h-9 flex items-center justify-center rounded-full"
            style={{ backgroundColor: cartCount > 0 ? PURPLE_SOFT : "#f3f4f6" }}
          >
            <ShoppingCart size={18} style={{ color: cartCount > 0 ? PURPLE : "#9ca3af" }} />
            {cartCount > 0 && (
              <span
                className="absolute -top-1 -right-1 w-4.5 h-4.5 rounded-full text-white text-[9px] font-bold flex items-center justify-center"
                style={{ backgroundColor: PURPLE, width: 17, height: 17 }}
              >
                {cartCount}
              </span>
            )}
          </button>
        </div>
        <p className="text-sm text-gray-400 mb-5">What people are ordering this week</p>

        {/* Grid */}
        <div className="grid grid-cols-2 gap-3">
          {trending.map((p) => {
            const inCart = cartItems.has(p.id);
            return (
              <div
                key={p.id}
                className="rounded-xl overflow-hidden border cursor-pointer relative"
                style={{ borderColor: inCart ? PURPLE : "#f0f0f0", borderWidth: inCart ? 2 : 1 }}
              >
                <div className="w-full h-48 bg-gray-100 relative">
                  <img
                    src={p.img}
                    alt={p.name}
                    className="w-full h-full object-cover"
                    onClick={() => setSelected(p)}
                  />
                  {/* Heart / add-to-cart button */}
                  <button
                    onClick={(e) => { e.stopPropagation(); onToggleCart(p.id); }}
                    className="absolute top-2 right-2 w-7 h-7 rounded-full flex items-center justify-center shadow-sm transition-colors"
                    style={{ backgroundColor: inCart ? PURPLE : "rgba(255,255,255,0.92)" }}
                  >
                    <Heart
                      size={13}
                      fill={inCart ? "white" : "none"}
                      stroke={inCart ? "white" : "#9ca3af"}
                    />
                  </button>
                </div>
                <div className="p-3" onClick={() => setSelected(p)}>
                  <p className="text-[11px] font-semibold text-gray-900 leading-snug line-clamp-2 mb-1.5">
                    {p.name}
                  </p>
                  <p className="text-[11px] font-bold mb-1.5" style={{ color: PURPLE }}>
                    {p.price}
                  </p>
                  <div className="flex items-center justify-between">
                    <StarRow rating={p.rating} />
                    <span className="text-[10px] text-gray-400">{p.orders} orders</span>
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}

// ── Screen: Cart ───────────────────────────────────────────────────────────────

function CartScreen({
  cartItems,
  onRemove,
  onConfirmOrder,
  onBack,
}: {
  cartItems: Set<number>;
  onRemove: (id: number) => void;
  onConfirmOrder: (links: string[]) => void;
  onBack: () => void;
}) {
  const cartProducts = trending.filter((p) => cartItems.has(p.id));

  return (
    <div className="flex-1 flex flex-col overflow-hidden">
      <div className="px-5 pt-12 pb-4 flex-shrink-0">
        <div className="flex items-center gap-3 mb-2">
          <BackBtn onBack={onBack} />
          <div>
            <h1 className="text-base font-bold text-gray-900">Your Cart</h1>
            <p className="text-[11px] text-gray-400">
              {cartProducts.length} {cartProducts.length === 1 ? "item" : "items"} saved
            </p>
          </div>
        </div>
      </div>

      <div className="flex-1 overflow-y-auto px-5 pb-4" style={{ scrollbarWidth: "none" }}>
        {cartProducts.length === 0 ? (
          <div className="flex flex-col items-center justify-center py-24 text-center">
            <div
              className="w-16 h-16 rounded-2xl flex items-center justify-center mb-4"
              style={{ backgroundColor: PURPLE_SOFT }}
            >
              <ShoppingCart size={26} style={{ color: PURPLE }} />
            </div>
            <p className="text-sm font-semibold text-gray-800 mb-1">Your cart is empty</p>
            <p className="text-xs text-gray-400">Tap the heart icon on trending items to save them here</p>
          </div>
        ) : (
          <div className="flex flex-col gap-3">
            {cartProducts.map((p) => (
              <div
                key={p.id}
                className="flex items-center gap-3 p-3 rounded-xl border"
                style={{ borderColor: "#f0f0f0" }}
              >
                <div className="w-14 h-14 rounded-xl overflow-hidden bg-gray-100 flex-shrink-0">
                  <img src={p.img} alt={p.name} className="w-full h-full object-cover" />
                </div>
                <div className="flex-1 min-w-0">
                  <p className="text-sm font-semibold text-gray-900 truncate">{p.name}</p>
                  <p className="text-xs font-bold mt-0.5" style={{ color: PURPLE }}>{p.price}</p>
                  <p className="text-[10px] text-gray-400 mt-0.5 truncate">{p.link}</p>
                </div>
                <button
                  onClick={() => onRemove(p.id)}
                  className="w-7 h-7 rounded-full bg-gray-100 flex items-center justify-center flex-shrink-0"
                >
                  <Trash2 size={13} className="text-gray-400" />
                </button>
              </div>
            ))}
          </div>
        )}
      </div>

      {cartProducts.length > 0 && (
        <div className="flex-shrink-0 px-5 pb-4 pt-2 border-t border-gray-100 bg-white">
          <div className="flex justify-between text-sm mb-3 px-1">
            <span className="text-gray-400">{cartProducts.length} {cartProducts.length === 1 ? "item" : "items"}</span>
            <span className="font-semibold text-gray-600">Price quotes on submission</span>
          </div>
          <PrimaryBtn
            label="Confirm and order"
            onClick={() => onConfirmOrder(cartProducts.map((p) => p.link))}
          />
        </div>
      )}
    </div>
  );
}

// ── Screen: Notifications ──────────────────────────────────────────────────────

const notifIconMap: Record<string, { bg: string; icon: React.ReactNode }> = {
  quote: { bg: "#fef3c7", icon: <MessageCircle size={15} style={{ color: "#b45309" }} /> },
  ship: { bg: "#dbeafe", icon: <Truck size={15} style={{ color: "#1d4ed8" }} /> },
  confirm: { bg: "#ccfbf1", icon: <Check size={15} style={{ color: "#0f766e" }} /> },
  deliver: { bg: "#dcfce7", icon: <CheckCircle2 size={15} style={{ color: "#15803d" }} /> },
  submit: { bg: "#f3f4f6", icon: <Package size={15} className="text-gray-400" /> },
};

function NotificationsScreen() {
  return (
    <div className="flex-1 overflow-y-auto" style={{ scrollbarWidth: "none" }}>
      <div className="px-5 pt-12 pb-8">
        <h1 className="text-xl font-extrabold text-gray-900 mb-5">Notifications</h1>
        <div className="flex flex-col gap-1">
          {notifs.map((n) => {
            const cfg = notifIconMap[n.type] || notifIconMap.submit;
            return (
              <div
                key={n.id}
                className="flex items-start gap-3 px-3 py-3.5 rounded-xl relative"
                style={{ backgroundColor: n.unread ? "#faf5ff" : "transparent" }}
              >
                {n.unread && (
                  <div className="absolute right-3 top-4 w-2 h-2 rounded-full" style={{ backgroundColor: PURPLE }} />
                )}
                <div
                  className="w-9 h-9 rounded-full flex items-center justify-center flex-shrink-0"
                  style={{ backgroundColor: cfg.bg }}
                >
                  {cfg.icon}
                </div>
                <div className="flex-1 min-w-0 pr-4">
                  <p className="text-sm text-gray-800 leading-snug font-medium">{n.msg}</p>
                  <p className="text-[11px] text-gray-400 mt-0.5">{n.time}</p>
                </div>
              </div>
            );
          })}
        </div>
      </div>
    </div>
  );
}

// ── Screen: Profile ────────────────────────────────────────────────────────────

function ProfileScreen() {
  const rows = [
    { Icon: MapPin, label: "Delivery address", value: "Jigjiga Yar, Hargeisa" },
    { Icon: Globe, label: "Language", value: "English (EN)" },
    { Icon: Star, label: "My reviews", value: "3 reviews" },
    { Icon: MessageCircle, label: "Contact support", value: null },
  ];
  return (
    <div className="flex-1 overflow-y-auto" style={{ scrollbarWidth: "none" }}>
      <div className="pt-12 pb-8">
        <div className="px-5 mb-6">
          <div className="flex items-center gap-4">
            <div
              className="w-14 h-14 rounded-2xl flex items-center justify-center text-white text-xl font-extrabold"
              style={{ backgroundColor: PURPLE }}
            >
              A
            </div>
            <div>
              <p className="text-base font-bold text-gray-900">Amina Hassan</p>
              <p className="text-sm text-gray-400">+252 63 451 2345</p>
            </div>
          </div>
        </div>
        <div
          className="mx-5 rounded-xl p-4 mb-6 grid grid-cols-3 gap-4"
          style={{ backgroundColor: PURPLE_SOFT }}
        >
          {[
            { num: "4", label: "Orders" },
            { num: "3", label: "Delivered" },
            { num: "$127", label: "Total spent" },
          ].map(({ num, label }) => (
            <div key={label} className="text-center">
              <p className="text-lg font-extrabold" style={{ color: PURPLE }}>{num}</p>
              <p className="text-[10px] text-gray-500 font-medium">{label}</p>
            </div>
          ))}
        </div>
        <div className="px-5">
          {rows.map(({ Icon, label, value }, i) => (
            <div
              key={i}
              className="flex items-center gap-3 py-4 border-b"
              style={{ borderColor: "#f3f4f6" }}
            >
              <Icon size={16} className="text-gray-400 flex-shrink-0" />
              <span className="flex-1 text-sm font-semibold text-gray-800">{label}</span>
              {value && <span className="text-xs text-gray-400">{value}</span>}
              <ChevronRight size={15} className="text-gray-300" />
            </div>
          ))}
        </div>
        <div className="px-5 mt-8">
          <button
            className="w-full py-3 rounded-xl text-sm font-semibold border text-gray-400"
            style={{ borderColor: "#e5e7eb" }}
          >
            Log out
          </button>
        </div>
      </div>
    </div>
  );
}

// ── App shell ──────────────────────────────────────────────────────────────────

export default function App() {
  const [activeTab, setActiveTab] = useState<TabId>("home");
  const [screen, setScreen] = useState<ScreenId>("home");
  const [showOrderDialog, setShowOrderDialog] = useState(false);
  const [pendingLink, setPendingLink] = useState("");
  const [cartItems, setCartItems] = useState<Set<number>>(new Set());
  const [orders, setOrders] = useState(baseOrders);
  const [multiInitialLink, setMultiInitialLink] = useState("");

  const goTab = (tab: TabId) => {
    setActiveTab(tab);
    setScreen(tab as ScreenId);
  };

  const handleLinkSubmit = (link: string) => {
    setPendingLink(link);
    setShowOrderDialog(true);
  };

  const handleYesOnly = () => {
    setShowOrderDialog(false);
    setScreen("order-detail-quoted");
    setActiveTab("orders");
  };

  const handleNoMore = () => {
    setMultiInitialLink(pendingLink);
    setShowOrderDialog(false);
    setScreen("multi-order");
  };

  const handleSubmitAll = (links: LinkItem[]) => {
    const batchId = `batch-${Date.now()}`;
    const newOrders = links.map((l, i) => ({
      id: `SQ-00${orders.length + i + 1}`,
      name: `Batch item ${i + 1}`,
      link: l.url.replace(/^https?:\/\//, "").slice(0, 40) + "...",
      status: "submitted",
      date: "4 Jul 2025",
      batchId,
      thumb: null as string | null,
    }));
    setOrders((prev) => [...newOrders, ...prev]);
    setScreen("orders");
    setActiveTab("orders");
  };

  const toggleCart = (id: number) => {
    setCartItems((prev) => {
      const next = new Set(prev);
      if (next.has(id)) next.delete(id);
      else next.add(id);
      return next;
    });
  };

  const handleCartConfirmOrder = (links: string[]) => {
    if (links.length === 1) {
      setPendingLink(links[0]);
      setShowOrderDialog(true);
      setScreen("home");
      setActiveTab("home");
    } else {
      setMultiInitialLink(links[0]);
      setScreen("multi-order");
    }
  };

  const mainTabs: ScreenId[] = ["home", "orders", "trending", "notifications", "profile"];
  const showNav = mainTabs.includes(screen);
  const unread = notifs.filter((n) => n.unread).length;
  const cartCount = cartItems.size;

  return (
    <div
      className="min-h-screen flex items-center justify-center"
      style={{ backgroundColor: "#e8e4ef", fontFamily: "'Plus Jakarta Sans', sans-serif" }}
    >
      {/* iPhone 15 frame */}
      <div
        className="relative flex flex-col bg-white overflow-hidden"
        style={{
          width: 393,
          height: 852,
          borderRadius: 52,
          boxShadow: "0 40px 100px rgba(67,20,117,0.22), 0 8px 24px rgba(0,0,0,0.12)",
        }}
      >
        {/* Status bar */}
        <div className="flex-shrink-0 flex items-center justify-between px-8 pt-3.5 pb-1 bg-white">
          <span className="text-[13px] font-bold text-gray-900">9:41</span>
          <div className="w-28 h-[30px] rounded-full bg-black" />
          <div className="flex items-center gap-1">
            <svg width="17" height="12" viewBox="0 0 17 12" fill="none">
              <rect x="0" y="5" width="3" height="7" rx="0.8" fill="#111" />
              <rect x="4.5" y="3" width="3" height="9" rx="0.8" fill="#111" />
              <rect x="9" y="1" width="3" height="11" rx="0.8" fill="#111" />
              <rect x="13.5" y="0" width="3" height="12" rx="0.8" fill="#111" />
            </svg>
          </div>
        </div>

        {/* Screen content */}
        <div className="flex-1 flex flex-col overflow-hidden relative">
          {screen === "home" && (
            <HomeScreen
              onSubmit={handleLinkSubmit}
              onTrendingTap={() => { setScreen("trending"); setActiveTab("trending"); }}
              cartCount={cartCount}
              onCartTap={() => setScreen("cart")}
            />
          )}
          {screen === "confirm" && (
            <ConfirmScreen
              onView={() => { setScreen("order-detail-quoted"); setActiveTab("orders"); }}
            />
          )}
          {screen === "orders" && (
            <OrdersScreen
              orders={orders}
              onOrderTap={() => setScreen("order-detail-quoted")}
              onShippedTap={() => setScreen("order-detail-shipped")}
            />
          )}
          {screen === "multi-order" && (
            <MultiOrderScreen
              initialLink={multiInitialLink}
              onSubmitAll={handleSubmitAll}
              onBack={() => { setScreen("home"); setActiveTab("home"); }}
            />
          )}
          {screen === "order-detail-quoted" && (
            <OrderDetailQuoted
              onPay={() => setScreen("payment")}
              onBack={() => { setScreen("orders"); setActiveTab("orders"); }}
            />
          )}
          {screen === "order-detail-shipped" && (
            <OrderDetailShipped
              onBack={() => { setScreen("orders"); setActiveTab("orders"); }}
            />
          )}
          {screen === "payment" && (
            <PaymentScreen
              onPaid={() => { setScreen("orders"); setActiveTab("orders"); }}
              onBack={() => setScreen("order-detail-quoted")}
            />
          )}
          {screen === "trending" && (
            <TrendingScreen
              cartItems={cartItems}
              onToggleCart={toggleCart}
              onCartTap={() => setScreen("cart")}
              onHome={() => { setScreen("home"); setActiveTab("home"); }}
            />
          )}
          {screen === "cart" && (
            <CartScreen
              cartItems={cartItems}
              onRemove={toggleCart}
              onConfirmOrder={handleCartConfirmOrder}
              onBack={() => setScreen(activeTab as ScreenId)}
            />
          )}
          {screen === "notifications" && <NotificationsScreen />}
          {screen === "profile" && <ProfileScreen />}

          {/* Order dialog overlay */}
          {showOrderDialog && (
            <OrderDialog
              onYes={handleYesOnly}
              onNo={handleNoMore}
              onDismiss={() => setShowOrderDialog(false)}
            />
          )}
        </div>

        {/* Bottom nav */}
        {showNav && (
          <BottomNav active={activeTab} onTab={goTab} unreadCount={unread} />
        )}
      </div>
    </div>
  );
}
