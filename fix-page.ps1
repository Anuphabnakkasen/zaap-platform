$ErrorActionPreference = 'Stop'
$repo = 'D:\projects\zaap-platform'
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

$src = @'
'use client';

import { useEffect, useMemo, useRef, useState } from 'react';
import { MERCHANTS, PROMO_BANNERS, type MerchantStore } from '@/data/zaap-feed';

type ServiceKey = 'food' | 'ride' | 'express' | 'parcel' | 'moving' | 'mart';
type NavTab = 'home' | 'history' | 'chat' | 'alerts' | 'account';

interface CartEntry {
  storeId: string;
  storeName: string;
  itemId: string;
  name: string;
  priceSatang: number;
  spice?: string;
  qty: number;
}

interface OrderTracker {
  orderId: string;
  status: string;
  storeName: string;
  totalSatang: number;
  raw: string;
}

const SERVICES: Array<{ key: ServiceKey; label: string; accent: 'orange' | 'gold' }> = [
  { key: 'food', label: '\u0E2D\u0E32\u0E2B\u0E32\u0E23', accent: 'orange' },
  { key: 'ride', label: '\u0E40\u0E23\u0E35\u0E22\u0E01\u0E23\u0E16', accent: 'gold' },
  { key: 'express', label: '\u0E2A\u0E48\u0E07\u0E02\u0E2D\u0E07', accent: 'gold' },
  { key: 'parcel', label: '\u0E1E\u0E31\u0E2A\u0E14\u0E38', accent: 'gold' },
  { key: 'moving', label: '\u0E22\u0E49\u0E32\u0E22\u0E1A\u0E49\u0E32\u0E19', accent: 'orange' },
  { key: 'mart', label: '\u0E23\u0E49\u0E32\u0E19\u0E2A\u0E30\u0E14\u0E27\u0E01\u0E0B\u0E37\u0E49\u0E2D', accent: 'gold' },
];

function UiIcon({
  name,
  size = 18,
  color = 'currentColor',
}: {
  name: 'pin' | 'chev' | 'bell' | 'search' | 'bolt' | 'arrow' | 'home' | 'history' | 'chat' | 'account' | 'close';
  size?: number;
  color?: string;
}) {
  const p = { width: size, height: size, viewBox: '0 0 24 24', fill: 'none' };
  switch (name) {
    case 'pin':
      return <svg {...p}><circle cx="12" cy="12" r="6" fill={color} /></svg>;
    case 'chev':
      return <svg {...p}><path d="M6 9l6 6 6-6" stroke={color} strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" /></svg>;
    case 'bell':
      return <svg {...p}><path d="M18 16v-5a6 6 0 10-12 0v5l-2 2h16l-2-2ZM10 20a2 2 0 004 0" stroke={color} strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" /></svg>;
    case 'search':
      return <svg {...p}><circle cx="11" cy="11" r="7" stroke={color} strokeWidth="2" /><path d="M20 20l-3.5-3.5" stroke={color} strokeWidth="2" strokeLinecap="round" /></svg>;
    case 'bolt':
      return <svg {...p}><path d="M13 2L4 14h7l-1 8 9-12h-7l1-8Z" fill={color} /></svg>;
    case 'arrow':
      return <svg {...p}><path d="M5 12h14M13 6l6 6-6 6" stroke={color} strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" /></svg>;
    case 'home':
      return <svg {...p}><path d="M3 10.5L12 3l9 7.5V20a1 1 0 01-1 1h-5v-6H9v6H4a1 1 0 01-1-1v-9.5Z" stroke={color} strokeWidth="2" strokeLinejoin="round" /></svg>;
    case 'history':
      return <svg {...p}><circle cx="12" cy="12" r="9" stroke={color} strokeWidth="2" /><path d="M12 7v5l3 2" stroke={color} strokeWidth="2" strokeLinecap="round" /></svg>;
    case 'chat':
      return <svg {...p}><path d="M4 6a2 2 0 012-2h12a2 2 0 012 2v9a2 2 0 01-2 2H9l-5 4V6Z" stroke={color} strokeWidth="2" strokeLinejoin="round" /></svg>;
    case 'account':
      return <svg {...p}><circle cx="12" cy="8" r="4" stroke={color} strokeWidth="2" /><path d="M4 20a8 8 0 0116 0" stroke={color} strokeWidth="2" strokeLinecap="round" /></svg>;
    case 'close':
      return <svg {...p}><path d="M6 6l12 12M18 6L6 18" stroke={color} strokeWidth="2.2" strokeLinecap="round" /></svg>;
  }
}

function ServiceIcon({ kind, accent }: { kind: ServiceKey; accent: 'orange' | 'gold' }) {
  const stroke = accent === 'orange' ? '#ff6a1a' : '#e4b457';
  const common = { width: 46, height: 46, viewBox: '0 0 64 64', fill: 'none' };
  switch (kind) {
    case 'food':
      return (
        <svg {...common}>
          <path d="M22 14c0-3 3-4 3-7M32 14c0-3 3-4 3-7M42 14c0-3 3-4 3-7" stroke={stroke} strokeWidth="2.6" strokeLinecap="round" />
          <path d="M14 34h36c0 10-7 16-18 16S14 44 14 34Z" stroke={stroke} strokeWidth="2.8" strokeLinejoin="round" />
          <path d="M11 34h42M24 50h16" stroke={stroke} strokeWidth="2.8" strokeLinecap="round" />
        </svg>
      );
    case 'ride':
      return (
        <svg {...common}>
          <path d="M25 18h14l2 6H23l2-6ZM12 36l4-12h32l4 12v10H12V36Z" stroke={stroke} strokeWidth="2.6" strokeLinejoin="round" />
          <circle cx="20" cy="46" r="4.5" fill="#12100c" stroke={stroke} strokeWidth="2.6" />
          <circle cx="44" cy="46" r="4.5" fill="#12100c" stroke={stroke} strokeWidth="2.6" />
        </svg>
      );
    case 'express':
      return (
        <svg {...common}>
          <path d="M22 20h26v24H22V20Z" stroke={stroke} strokeWidth="2.6" strokeLinejoin="round" />
          <path d="M22 28h26M8 28h10M11 36h7M6 44h12" stroke={stroke} strokeWidth="2.6" strokeLinecap="round" />
        </svg>
      );
    case 'parcel':
      return (
        <svg {...common}>
          <path d="M16 20h32v28H16V20ZM16 28h32M28 20v8" stroke={stroke} strokeWidth="2.6" strokeLinejoin="round" />
          <circle cx="46" cy="46" r="8" fill="#12100c" stroke={stroke} strokeWidth="2.5" />
          <path d="M42.5 46l2.3 2.3 4.8-4.8" stroke={stroke} strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" />
        </svg>
      );
    case 'moving':
      return (
        <svg {...common}>
          <path d="M14 22h24v22H14V22ZM38 29h10l6 7v8H38V29Z" stroke={stroke} strokeWidth="2.6" strokeLinejoin="round" />
          <path d="M5 31h6M7 38h4" stroke={stroke} strokeWidth="2.6" strokeLinecap="round" />
          <circle cx="22" cy="46" r="4.5" fill="#12100c" stroke={stroke} strokeWidth="2.6" />
          <circle cx="46" cy="46" r="4.5" fill="#12100c" stroke={stroke} strokeWidth="2.6" />
        </svg>
      );
    case 'mart':
      return (
        <svg {...common}>
          <path d="M14 24h36v26H14V24ZM12 24l4-10h32l4 10" stroke={stroke} strokeWidth="2.6" strokeLinejoin="round" />
          <path d="M22 50V36h10v14M38 35h10l-2 9h-7" stroke={stroke} strokeWidth="2.5" strokeLinejoin="round" />
        </svg>
      );
  }
}

export default function HomePage() {
  const [city, setCity] = useState('\u0E01\u0E23\u0E38\u0E07\u0E40\u0E17\u0E1E\u0E21\u0E2B\u0E32\u0E19\u0E04\u0E23');
  const [search, setSearch] = useState('');
  const [category, setCategory] = useState<string>('\u0E17\u0E31\u0E49\u0E07\u0E2B\u0E21\u0E14');
  const [tab, setTab] = useState<NavTab>('home');
  const [logoMissing, setLogoMissing] = useState(false);

  const [promoIdx, setPromoIdx] = useState(0);
  const carouselRef = useRef<HTMLDivElement | null>(null);

  const [activeStore, setActiveStore] = useState<MerchantStore | null>(null);
  const [selectedSpice, setSelectedSpice] = useState<Record<string, string>>({});
  const [cart, setCart] = useState<CartEntry[]>([]);
  const [cartOpen, setCartOpen] = useState(false);

  const [token, setToken] = useState('');
  const [sending, setSending] = useState(false);
  const [toast, setToast] = useState<string | null>(null);
  const [tracker, setTracker] = useState<OrderTracker | null>(null);
  const [couponClaimed, setCouponClaimed] = useState(false);

  const categories = [
    '\u0E17\u0E31\u0E49\u0E07\u0E2B\u0E21\u0E14',
    '\u0E44\u0E01\u0E48\u0E17\u0E2D\u0E14 & \u0E02\u0E2D\u0E07\u0E01\u0E34\u0E19\u0E40\u0E25\u0E48\u0E19',
    '\u0E2A\u0E49\u0E21\u0E15\u0E33 & \u0E22\u0E33',
    '\u0E08\u0E32\u0E19\u0E14\u0E48\u0E27\u0E19',
  ];

  useEffect(() => {
    if (PROMO_BANNERS.length <= 1) return;
    const t = setInterval(() => {
      setPromoIdx((prev) => {
        const next = (prev + 1) % PROMO_BANNERS.length;
        const el = carouselRef.current;
        if (el) el.scrollTo({ left: next * el.clientWidth, behavior: 'smooth' });
        return next;
      });
    }, 4500);
    return () => clearInterval(t);
  }, []);

  function goPromo(index: number) {
    const wrapped = (index + PROMO_BANNERS.length) % PROMO_BANNERS.length;
    setPromoIdx(wrapped);
    const el = carouselRef.current;
    if (el) el.scrollTo({ left: wrapped * el.clientWidth, behavior: 'smooth' });
  }

  const filteredMerchants = useMemo(() => {
    const q = search.trim().toLowerCase();
    return MERCHANTS.filter((m) => {
      const okCat = category === '\u0E17\u0E31\u0E49\u0E07\u0E2B\u0E21\u0E14' || m.category === category;
      const okQ =
        !q ||
        m.name.toLowerCase().includes(q) ||
        m.menu.some((item) => item.name.toLowerCase().includes(q));
      return okCat && okQ;
    });
  }, [search, category]);

  const totalQty = cart.reduce((sum, c) => sum + c.qty, 0);
  const subtotalSatang = cart.reduce((sum, c) => sum + c.priceSatang * c.qty, 0);
  const deliveryFeeSatang = useMemo(() => {
    if (cart.length === 0) return 0;
    if (couponClaimed || subtotalSatang >= 15000) return 0;
    const firstStore = MERCHANTS.find((m) => m.id === cart[0].storeId);
    return firstStore?.deliveryFeeSatang ?? 2000;
  }, [cart, couponClaimed, subtotalSatang]);

  function addToCart(store: MerchantStore, itemId: string) {
    const menuItem = store.menu.find((m) => m.id === itemId);
    if (!menuItem) return;
    const spice = selectedSpice[menuItem.id] ?? menuItem.spiceOptions?.[0];

    setCart((prev) => {
      const idx = prev.findIndex((c) => c.itemId === menuItem.id && c.spice === spice);
      if (idx >= 0) {
        const copy = [...prev];
        copy[idx] = { ...copy[idx], qty: copy[idx].qty + 1 };
        return copy;
      }
      return [
        ...prev,
        {
          storeId: store.id,
          storeName: store.name,
          itemId: menuItem.id,
          name: menuItem.name,
          priceSatang: menuItem.priceSatang,
          spice,
          qty: 1,
        },
      ];
    });
    setToast(`\u0E40\u0E1E\u0E34\u0E48\u0E21 "${menuItem.name}" \u0E25\u0E07\u0E15\u0E30\u0E01\u0E23\u0E49\u0E32\u0E41\u0E25\u0E49\u0E27`);
  }

  function changeQty(index: number, delta: number) {
    setCart((prev) => {
      const nextQty = prev[index].qty + delta;
      if (nextQty <= 0) return prev.filter((_, i) => i !== index);
      return prev.map((c, i) => (i === index ? { ...c, qty: nextQty } : c));
    });
  }

  async function submitOrder() {
    if (cart.length === 0) return;
    setSending(true);
    setToast(null);
    try {
      const key = `zaap-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`;
      const headers: Record<string, string> = {
        'Content-Type': 'application/json',
        'Idempotency-Key': key,
      };
      if (token.trim()) headers.Authorization = `Bearer ${token.trim()}`;

      const res = await fetch('/api/orders', {
        method: 'POST',
        headers,
        body: JSON.stringify({
          merchant_id: '00000000-0000-0000-0000-000000000001',
          currency: 'THB',
          delivery_fee_satang: deliveryFeeSatang,
          items: cart.map((c) => ({
            item_name: c.spice ? `${c.name} (${c.spice})` : c.name,
            unit_price_satang: c.priceSatang,
            quantity: c.qty,
          })),
        }),
      });
      const json = await res.json();
      const orderId = json?.order?.id ?? json?.id ?? key;
      setTracker({
        orderId: String(orderId),
        status: res.ok ? '\u0E23\u0E31\u0E1A\u0E2D\u0E2D\u0E40\u0E14\u0E2D\u0E23\u0E4C\u0E41\u0E25\u0E49\u0E27 \u2022 \u0E01\u0E33\u0E25\u0E31\u0E07\u0E2B\u0E32\u0E23\u0E31\u0E1A\u0E44\u0E23\u0E40\u0E14\u0E2D\u0E23\u0E4C' : `HTTP ${res.status}`,
        storeName: cart[0].storeName,
        totalSatang: subtotalSatang + deliveryFeeSatang,
        raw: JSON.stringify(json),
      });
      if (res.ok) {
        setCart([]);
        setCartOpen(false);
        setActiveStore(null);
      }
      setToast(`\u0E2A\u0E48\u0E07\u0E04\u0E33\u0E2A\u0E31\u0E48\u0E07\u0E0B\u0E37\u0E49\u0E2D\u0E41\u0E25\u0E49\u0E27 (HTTP ${res.status})`);
    } catch (e) {
      setToast(e instanceof Error ? e.message : '\u0E2A\u0E31\u0E48\u0E07\u0E2D\u0E2D\u0E40\u0E14\u0E2D\u0E23\u0E4C\u0E44\u0E21\u0E48\u0E2A\u0E33\u0E40\u0E23\u0E47\u0E08');
    } finally {
      setSending(false);
    }
  }

  const goldBorder = '1px solid rgba(217, 164, 67, 0.5)';
  const cardBg = 'linear-gradient(180deg, rgba(35, 27, 14, 0.92) 0%, rgba(16, 14, 11, 0.98) 100%)';

  return (
    <div style={{ minHeight: '100vh', background: '#070707', color: '#f5efe2', fontFamily: 'system-ui, -apple-system, sans-serif', display: 'flex', justifyContent: 'center' }}>
      <style>{`.zaap-noscroll::-webkit-scrollbar{display:none}`}</style>
      <div style={{ width: '100%', maxWidth: 460, minHeight: '100vh', background: 'radial-gradient(circle at 50% 10%, rgba(212,155,55,0.14), transparent 46%), #080808', position: 'relative', paddingBottom: 150, borderLeft: '1px solid #1b1710', borderRight: '1px solid #1b1710' }}>
        <header style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '14px 16px 6px' }}>
          <button
            onClick={() =>
              setCity((c) =>
                c === '\u0E01\u0E23\u0E38\u0E07\u0E40\u0E17\u0E1E\u0E21\u0E2B\u0E32\u0E19\u0E04\u0E23'
                  ? '\u0E19\u0E19\u0E17\u0E1A\u0E38\u0E23\u0E35'
                  : c === '\u0E19\u0E19\u0E17\u0E1A\u0E38\u0E23\u0E35'
                    ? '\u0E40\u0E0A\u0E35\u0E22\u0E07\u0E43\u0E2B\u0E21\u0E48'
                    : '\u0E01\u0E23\u0E38\u0E07\u0E40\u0E17\u0E1E\u0E21\u0E2B\u0E32\u0E19\u0E04\u0E23'
              )
            }
            style={{ display: 'flex', alignItems: 'center', gap: 6, padding: '7px 12px', borderRadius: 12, background: '#12100c', border: goldBorder, color: '#f3d48c', fontSize: 13.5, fontWeight: 600, cursor: 'pointer' }}
          >
            <UiIcon name="pin" size={12} color="#ff6a1a" />
            <span>{city}</span>
            <UiIcon name="chev" size={15} color="#f3d48c" />
          </button>

          <div style={{ display: 'flex', alignItems: 'center', gap: 10, color: '#e5be6b' }}>
            {tracker && (
              <button
                onClick={() => setTab('history')}
                style={{ fontSize: 11, fontWeight: 700, padding: '5px 9px', borderRadius: 999, border: '1px solid #ff7b29', background: '#26140b', color: '#ffb482', cursor: 'pointer' }}
              >
                {'\u0E15\u0E34\u0E14\u0E15\u0E32\u0E21\u0E2D\u0E2D\u0E40\u0E14\u0E2D\u0E23\u0E4C'}
              </button>
            )}
            <button onClick={() => setTab('alerts')} aria-label={'\u0E41\u0E08\u0E49\u0E07\u0E40\u0E15\u0E37\u0E2D\u0E19'} style={{ background: 'none', border: 0, color: 'inherit', cursor: 'pointer', display: 'flex', alignItems: 'center' }}>
              <UiIcon name="bell" size={20} color="#e5be6b" />
            </button>
          </div>
        </header>

        <section style={{ textAlign: 'center', padding: '4px 16px 10px' }}>
          {!logoMissing ? (
            <img
              src="/logo-zaap.png"
              alt={'\u0E41\u0E0B\u0E1B ZAAP'}
              onError={() => setLogoMissing(true)}
              style={{ maxWidth: 210, height: 'auto', margin: '0 auto 4px', display: 'block', filter: 'drop-shadow(0 8px 20px rgba(255,106,26,0.22))' }}
            />
          ) : (
            <div style={{ margin: '2px auto 4px' }}>
              <div style={{ fontSize: 48, fontWeight: 900, lineHeight: 1, fontStyle: 'italic', background: 'linear-gradient(180deg, #fff3c4 0%, #e3ad44 52%, #9a5b13 100%)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
                {'\u0E41\u0E0B\u0E1B'}
              </div>
              <div style={{ fontSize: 22, fontWeight: 900, letterSpacing: 3, color: '#ff7b29', marginTop: -3 }}>ZAAP</div>
            </div>
          )}
          <div style={{ fontSize: 14, fontWeight: 600, color: '#f3e5c3' }}>{'\u0E2A\u0E31\u0E48\u0E07\u0E44\u0E27 \u0E2D\u0E23\u0E48\u0E2D\u0E22\u0E16\u0E36\u0E07\u0E1A\u0E49\u0E32\u0E19 \u2022 \u0E1A\u0E23\u0E34\u0E01\u0E32\u0E23\u0E04\u0E23\u0E1A\u0E27\u0E07\u0E08\u0E23'}</div>
        </section>

        <div style={{ padding: '0 16px 12px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 10, padding: '11px 14px', borderRadius: 15, background: '#12100c', border: goldBorder }}>
            <UiIcon name="search" size={18} color="#e5be6b" />
            <input
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder={'\u0E04\u0E49\u0E19\u0E2B\u0E32\u0E23\u0E49\u0E32\u0E19\u0E14\u0E31\u0E07 \u0E40\u0E21\u0E19\u0E39\u0E44\u0E01\u0E48\u0E17\u0E2D\u0E14 \u0E2A\u0E49\u0E21\u0E15\u0E33...'}
              style={{ flex: 1, background: 'transparent', border: 0, outline: 'none', color: '#fff4dc', fontSize: 14.5 }}
            />
            {search && (
              <button onClick={() => setSearch('')} style={{ background: 'none', border: 0, color: '#c4ad7c', cursor: 'pointer', display: 'flex' }}>
                <UiIcon name="close" size={16} color="#c4ad7c" />
              </button>
            )}
          </div>
        </div>

        {/* Promo Carousel (no desktop scrollbar) */}
        <div style={{ padding: '0 16px 14px' }}>
          <div
            ref={carouselRef}
            className="zaap-noscroll"
            onScroll={(e) => {
              const el = e.currentTarget;
              if (el.clientWidth > 0) {
                setPromoIdx(Math.round(el.scrollLeft / el.clientWidth));
              }
            }}
            style={{ display: 'flex', overflowX: 'auto', scrollSnapType: 'x mandatory', scrollbarWidth: 'none', borderRadius: 16 }}
          >
            {PROMO_BANNERS.map((b) => (
              <div
                key={b.id}
                style={{ minWidth: '100%', flex: '0 0 100%', scrollSnapAlign: 'start', padding: '13px 15px', boxSizing: 'border-box', borderRadius: 16, background: cardBg, border: goldBorder, display: 'flex', flexDirection: 'column', justifyContent: 'space-between', gap: 8 }}
              >
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                  <span style={{ fontSize: 10.5, fontWeight: 700, padding: '2px 8px', borderRadius: 999, background: '#2a170c', color: '#ff9d5c', border: '1px solid rgba(255,123,41,0.4)' }}>
                    {b.tag}
                  </span>
                  <button
                    onClick={() => {
                      const target = MERCHANTS.find((m) => m.id === b.merchantId) ?? MERCHANTS[0];
                      setActiveStore(target);
                    }}
                    style={{ padding: '5px 12px', borderRadius: 10, border: 0, background: 'linear-gradient(90deg, #ff7a1a 0%, #d45208 100%)', color: '#fff', fontWeight: 800, fontSize: 12, cursor: 'pointer' }}
                  >
                    {b.cta}
                  </button>
                </div>
                <div>
                  <div style={{ fontSize: 14, fontWeight: 800, color: '#f9e3a8' }}>{b.title}</div>
                  <div style={{ fontSize: 11.5, color: '#c4ad7c', marginTop: 2 }}>{b.subtitle}</div>
                </div>
              </div>
            ))}
          </div>
          <div style={{ display: 'flex', justifyContent: 'center', gap: 6, marginTop: 8 }}>
            {PROMO_BANNERS.map((b, i) => (
              <button
                key={b.id}
                onClick={() => goPromo(i)}
                aria-label={`slide ${i + 1}`}
                style={{ width: i === promoIdx ? 18 : 7, height: 7, borderRadius: 999, border: 0, padding: 0, cursor: 'pointer', background: i === promoIdx ? '#ff7b29' : 'rgba(229,190,107,0.35)', transition: 'width 0.2s ease' }}
              />
            ))}
          </div>
        </div>

        <section style={{ padding: '0 16px 16px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 6, marginBottom: 10 }}>
            <h1 style={{ margin: 0, fontSize: 18, fontWeight: 800, color: '#f7e5b7' }}>{'\u0E1A\u0E23\u0E34\u0E01\u0E32\u0E23\u0E2B\u0E25\u0E31\u0E01'}</h1>
            <UiIcon name="bolt" size={18} color="#ff7b29" />
          </div>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 10 }}>
            {SERVICES.map((svc) => (
              <button
                key={svc.key}
                onClick={() => {
                  if (svc.key === 'food') setActiveStore(MERCHANTS[0]);
                  else setToast(`\u0E42\u0E2B\u0E21\u0E14 ${svc.label} \u0E40\u0E15\u0E23\u0E35\u0E22\u0E21\u0E40\u0E1B\u0E34\u0E14\u0E43\u0E2B\u0E49\u0E1A\u0E23\u0E34\u0E01\u0E32\u0E23`);
                }}
                style={{ background: cardBg, border: goldBorder, borderRadius: 16, padding: '12px 6px 10px', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 6, cursor: 'pointer' }}
              >
                <ServiceIcon kind={svc.key} accent={svc.accent} />
                <span style={{ fontSize: 13.5, fontWeight: 700, color: '#f4e4bf' }}>{svc.label}</span>
              </button>
            ))}
          </div>
        </section>

        <section style={{ padding: '0 16px' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 8 }}>
            <h2 style={{ margin: 0, fontSize: 17, fontWeight: 800, color: '#f7e5b7' }}>{'\u0E23\u0E49\u0E32\u0E19\u0E14\u0E31\u0E07 & \u0E14\u0E35\u0E25\u0E41\u0E19\u0E30\u0E19\u0E33'}</h2>
            <span style={{ fontSize: 12, color: '#c4ad7c' }}>{filteredMerchants.length} {'\u0E23\u0E49\u0E32\u0E19'}</span>
          </div>

          <div className="zaap-noscroll" style={{ display: 'flex', gap: 8, overflowX: 'auto', scrollbarWidth: 'none', marginBottom: 12 }}>
            {categories.map((cat) => {
              const active = category === cat;
              return (
                <button
                  key={cat}
                  onClick={() => setCategory(cat)}
                  style={{ flexShrink: 0, padding: '6px 12px', borderRadius: 999, border: active ? '1px solid #ff7b29' : goldBorder, background: active ? '#2b160c' : '#12100c', color: active ? '#ffb482' : '#e4c98e', fontSize: 12.5, fontWeight: 700, cursor: 'pointer' }}
                >
                  {cat}
                </button>
              );
            })}
          </div>

          <div style={{ display: 'grid', gap: 12 }}>
            {filteredMerchants.map((store) => (
              <div
                key={store.id}
                onClick={() => setActiveStore(store)}
                style={{ background: cardBg, border: goldBorder, borderRadius: 16, padding: 14, cursor: 'pointer' }}
              >
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: 8 }}>
                  <div>
                    <span style={{ fontSize: 10.5, fontWeight: 700, color: '#ffb482', background: '#26140b', padding: '2px 8px', borderRadius: 999 }}>
                      {store.badge}
                    </span>
                    <div style={{ fontSize: 16, fontWeight: 800, color: '#fff3d4', marginTop: 6 }}>{store.name}</div>
                    <div style={{ fontSize: 12, color: '#c4ad7c', marginTop: 2 }}>
                      {store.rating} / 5 • {store.eta} • {'\u0E04\u0E48\u0E32\u0E2A\u0E48\u0E07'} ฿{store.deliveryFeeSatang / 100}
                    </div>
                  </div>
                  <span style={{ padding: '6px 11px', borderRadius: 10, background: '#ff6a1a', color: '#fff', fontSize: 12, fontWeight: 800 }}>
                    {'\u0E14\u0E39\u0E40\u0E21\u0E19\u0E39'}
                  </span>
                </div>
                <div style={{ marginTop: 10, paddingTop: 8, borderTop: '1px solid rgba(217,164,67,0.2)', fontSize: 12, color: '#f3d48c' }}>
                  {'\u0E42\u0E1B\u0E23\u0E42\u0E21\u0E0A\u0E31\u0E19'}: {store.promoText}
                </div>
              </div>
            ))}
          </div>
        </section>

        {toast && (
          <div style={{ position: 'fixed', left: '50%', transform: 'translateX(-50%)', bottom: 120, zIndex: 45, background: '#1a140b', border: '1px solid #ff7b29', color: '#ffe5ad', padding: '8px 14px', borderRadius: 12, fontSize: 12.5, maxWidth: 420 }}>
            {toast}
          </div>
        )}

        <div style={{ position: 'fixed', left: '50%', transform: 'translateX(-50%)', bottom: 68, width: '100%', maxWidth: 460, padding: '0 12px', boxSizing: 'border-box', zIndex: 25, display: 'grid', gap: 6 }}>
          {totalQty > 0 ? (
            <button
              onClick={() => setCartOpen(true)}
              style={{ width: '100%', display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '12px 16px', borderRadius: 14, border: '1px solid #ffd27d', background: 'linear-gradient(90deg, #ff7a1a 0%, #d45208 100%)', color: '#fff', fontWeight: 800, fontSize: 14, cursor: 'pointer' }}
            >
              <span>{'\u0E15\u0E30\u0E01\u0E23\u0E49\u0E32'} ({totalQty} {'\u0E23\u0E32\u0E22\u0E01\u0E32\u0E23'})</span>
              <span style={{ display: 'inline-flex', alignItems: 'center', gap: 4 }}>
                ฿{((subtotalSatang + deliveryFeeSatang) / 100).toFixed(0)} • {'\u0E44\u0E1B\u0E0A\u0E33\u0E23\u0E30\u0E40\u0E07\u0E34\u0E19'}
                <UiIcon name="arrow" size={16} color="#fff" />
              </span>
            </button>
          ) : (
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '9px 14px', borderRadius: 14, background: 'linear-gradient(90deg, #1b150c 0%, #2c1d0d 55%, #1b150c 100%)', border: goldBorder }}>
              <span style={{ fontSize: 13.5, fontWeight: 600, color: '#f6dfa4' }}>
                {couponClaimed ? '\u0E23\u0E31\u0E1A\u0E04\u0E39\u0E1B\u0E2D\u0E07\u0E2A\u0E48\u0E07\u0E1F\u0E23\u0E35\u0E40\u0E23\u0E35\u0E22\u0E1A\u0E23\u0E49\u0E2D\u0E22\u0E41\u0E25\u0E49\u0E27' : '\u0E04\u0E39\u0E1B\u0E2D\u0E07\u0E2A\u0E48\u0E07\u0E1F\u0E23\u0E35\u0E43\u0E19\u0E1E\u0E37\u0E49\u0E19\u0E17\u0E35\u0E48\u0E02\u0E2D\u0E07\u0E04\u0E38\u0E13'}
              </span>
              <button
                onClick={() => setCouponClaimed(true)}
                style={{ padding: '6px 12px', borderRadius: 10, border: 0, background: 'linear-gradient(90deg, #ff7a1a 0%, #ff4d00 100%)', color: '#fff', fontWeight: 800, fontSize: 12.5, cursor: 'pointer', display: 'inline-flex', alignItems: 'center', gap: 4 }}
              >
                <span>{couponClaimed ? '\u0E43\u0E0A\u0E49\u0E07\u0E32\u0E19\u0E41\u0E25\u0E49\u0E27' : '\u0E01\u0E14\u0E23\u0E31\u0E1A\u0E40\u0E25\u0E22'}</span>
                {!couponClaimed && <UiIcon name="arrow" size={14} color="#fff" />}
              </button>
            </div>
          )}
        </div>

        <nav style={{ position: 'fixed', left: '50%', transform: 'translateX(-50%)', bottom: 0, width: '100%', maxWidth: 460, height: 66, background: '#0c0b09', borderTop: '1px solid #2b2214', display: 'grid', gridTemplateColumns: 'repeat(5, 1fr)', zIndex: 30 }}>
          {(
            [
              ['home', '\u0E2B\u0E19\u0E49\u0E32\u0E41\u0E23\u0E01', 'home'],
              ['history', '\u0E1B\u0E23\u0E30\u0E27\u0E31\u0E15\u0E34', 'history'],
              ['chat', '\u0E41\u0E0A\u0E17', 'chat'],
              ['alerts', '\u0E41\u0E08\u0E49\u0E07\u0E40\u0E15\u0E37\u0E2D\u0E19', 'bell'],
              ['account', '\u0E1A\u0E31\u0E0D\u0E0A\u0E35', 'account'],
            ] as const
          ).map(([key, label, icon]) => {
            const active = tab === key;
            const c = active ? '#ff7b29' : '#d6be8a';
            return (
              <button
                key={key}
                onClick={() => setTab(key)}
                style={{ background: 'none', border: 0, color: c, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 3, fontSize: 11, fontWeight: active ? 700 : 500, cursor: 'pointer' }}
              >
                <UiIcon name={icon} size={19} color={c} />
                <span>{label}</span>
              </button>
            );
          })}
        </nav>

        {activeStore && (
          <div style={{ position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.78)', display: 'flex', alignItems: 'flex-end', justifyContent: 'center', zIndex: 50 }}>
            <div style={{ width: '100%', maxWidth: 460, maxHeight: '82vh', overflowY: 'auto', background: '#12100d', borderTopLeftRadius: 22, borderTopRightRadius: 22, border: goldBorder, padding: 18 }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 10 }}>
                <div>
                  <strong style={{ fontSize: 18, color: '#f7e5b7' }}>{activeStore.name}</strong>
                  <div style={{ fontSize: 12, color: '#c4ad7c' }}>{activeStore.rating} / 5 • {activeStore.eta}</div>
                </div>
                <button onClick={() => setActiveStore(null)} style={{ background: 'none', border: 0, color: '#d6be8a', cursor: 'pointer' }}>
                  <UiIcon name="close" size={20} color="#d6be8a" />
                </button>
              </div>
              <div style={{ display: 'grid', gap: 10 }}>
                {activeStore.menu.map((m) => (
                  <div key={m.id} style={{ padding: 12, borderRadius: 14, background: '#19150f', border: '1px solid #2b2316' }}>
                    <div style={{ display: 'flex', justifyContent: 'space-between', gap: 8 }}>
                      <div>
                        <div style={{ fontWeight: 700, color: '#fff4dc' }}>{m.name}</div>
                        <div style={{ fontSize: 12, color: '#b59f72', marginTop: 2 }}>{m.description}</div>
                      </div>
                      <strong style={{ color: '#ffb482' }}>฿{m.priceSatang / 100}</strong>
                    </div>
                    {m.spiceOptions && (
                      <div style={{ display: 'flex', gap: 6, flexWrap: 'wrap', marginTop: 8 }}>
                        {m.spiceOptions.map((opt) => {
                          const picked = (selectedSpice[m.id] ?? m.spiceOptions?.[0]) === opt;
                          return (
                            <button
                              key={opt}
                              onClick={() => setSelectedSpice((s) => ({ ...s, [m.id]: opt }))}
                              style={{ padding: '4px 9px', borderRadius: 8, border: picked ? '1px solid #ff7b29' : '1px solid #352b1a', background: picked ? '#2d170c' : '#110f0b', color: '#f3d48c', fontSize: 11.5, cursor: 'pointer' }}
                            >
                              {opt}
                            </button>
                          );
                        })}
                      </div>
                    )}
                    <button
                      onClick={() => addToCart(activeStore, m.id)}
                      style={{ marginTop: 10, width: '100%', padding: '9px 12px', borderRadius: 10, border: 0, background: '#ff6a1a', color: '#fff', fontWeight: 800, cursor: 'pointer' }}
                    >
                      {'+ \u0E40\u0E1E\u0E34\u0E48\u0E21\u0E25\u0E07\u0E15\u0E30\u0E01\u0E23\u0E49\u0E32'}
                    </button>
                  </div>
                ))}
              </div>
            </div>
          </div>
        )}

        {cartOpen && (
          <div style={{ position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.8)', display: 'flex', alignItems: 'flex-end', justifyContent: 'center', zIndex: 55 }}>
            <div style={{ width: '100%', maxWidth: 460, background: '#12100d', borderTopLeftRadius: 22, borderTopRightRadius: 22, border: goldBorder, padding: 18 }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 12 }}>
                <strong style={{ fontSize: 17, color: '#f7e5b7' }}>{'\u0E15\u0E30\u0E01\u0E23\u0E49\u0E32\u0E02\u0E2D\u0E07\u0E09\u0E31\u0E19'}</strong>
                <button onClick={() => setCartOpen(false)} style={{ background: 'none', border: 0, color: '#d6be8a', cursor: 'pointer' }}>
                  <UiIcon name="close" size={20} color="#d6be8a" />
                </button>
              </div>
              <div style={{ display: 'grid', gap: 8, marginBottom: 12 }}>
                {cart.map((c, idx) => (
                  <div key={`${c.itemId}-${idx}`} style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: 10, borderRadius: 12, background: '#19150f' }}>
                    <div>
                      <div style={{ fontSize: 13.5, fontWeight: 700 }}>{c.name}</div>
                      <div style={{ fontSize: 11.5, color: '#c4ad7c' }}>{c.spice ? `${c.spice} • ` : ''}฿{(c.priceSatang * c.qty) / 100}</div>
                    </div>
                    <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
                      <button onClick={() => changeQty(idx, -1)} style={{ width: 28, height: 28, borderRadius: 8, border: '1px solid #3a2f1d', background: '#100e0b', color: '#fff', cursor: 'pointer' }}>-</button>
                      <span style={{ minWidth: 16, textAlign: 'center' }}>{c.qty}</span>
                      <button onClick={() => changeQty(idx, 1)} style={{ width: 28, height: 28, borderRadius: 8, border: 0, background: '#ff6a1a', color: '#fff', cursor: 'pointer' }}>+</button>
                    </div>
                  </div>
                ))}
              </div>
              <div style={{ fontSize: 13, display: 'grid', gap: 4, marginBottom: 10, color: '#e4c98e' }}>
                <div style={{ display: 'flex', justifyContent: 'space-between' }}><span>{'\u0E04\u0E48\u0E32\u0E2D\u0E32\u0E2B\u0E32\u0E23'}</span><span>฿{(subtotalSatang / 100).toFixed(0)}</span></div>
                <div style={{ display: 'flex', justifyContent: 'space-between' }}><span>{'\u0E04\u0E48\u0E32\u0E2A\u0E48\u0E07'}</span><span>{deliveryFeeSatang === 0 ? '\u0E1F\u0E23\u0E35' : `฿${deliveryFeeSatang / 100}`}</span></div>
                <div style={{ display: 'flex', justifyContent: 'space-between', fontWeight: 800, color: '#fff4dc' }}><span>{'\u0E23\u0E27\u0E21'}</span><span>฿{((subtotalSatang + deliveryFeeSatang) / 100).toFixed(0)}</span></div>
              </div>
              <input
                value={token}
                onChange={(e) => setToken(e.target.value)}
                placeholder={'Bearer token (\u0E16\u0E49\u0E32\u0E21\u0E35)'}
                style={{ width: '100%', boxSizing: 'border-box', padding: '9px 12px', borderRadius: 10, border: '1px solid #352b1a', background: '#090807', color: '#fff', marginBottom: 10 }}
              />
              <button
                disabled={sending}
                onClick={submitOrder}
                style={{ width: '100%', padding: 12, borderRadius: 12, border: 0, background: 'linear-gradient(90deg, #ff7a1a 0%, #d45208 100%)', color: '#fff', fontWeight: 800, cursor: 'pointer' }}
              >
                {sending ? '\u0E01\u0E33\u0E25\u0E31\u0E07\u0E2A\u0E48\u0E07\u0E2D\u0E2D\u0E40\u0E14\u0E2D\u0E23\u0E4C...' : '\u0E22\u0E37\u0E19\u0E22\u0E31\u0E19\u0E2A\u0E31\u0E48\u0E07\u0E2D\u0E32\u0E2B\u0E32\u0E23 (POST /api/orders)'}
              </button>
            </div>
          </div>
        )}

        {tab === 'history' && (
          <div style={{ position: 'fixed', inset: '0 0 66px 0', background: 'rgba(7,7,7,0.96)', display: 'flex', justifyContent: 'center', zIndex: 40, overflowY: 'auto' }}>
            <div style={{ width: '100%', maxWidth: 460, padding: 18 }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 14 }}>
                <strong style={{ fontSize: 18, color: '#f7e5b7' }}>{'\u0E1B\u0E23\u0E30\u0E27\u0E31\u0E15\u0E34 & \u0E15\u0E34\u0E14\u0E15\u0E32\u0E21\u0E2D\u0E2D\u0E40\u0E14\u0E2D\u0E23\u0E4C'}</strong>
                <button onClick={() => setTab('home')} style={{ background: 'none', border: 0, color: '#ff7b29', fontWeight: 700, cursor: 'pointer' }}>{'\u0E01\u0E25\u0E31\u0E1A\u0E2B\u0E19\u0E49\u0E32\u0E41\u0E23\u0E01'}</button>
              </div>
              {tracker ? (
                <div style={{ padding: 14, borderRadius: 16, background: cardBg, border: goldBorder }}>
                  <div style={{ fontSize: 12, color: '#ffb482', fontWeight: 700 }}>{tracker.status}</div>
                  <div style={{ fontSize: 16, fontWeight: 800, marginTop: 4 }}>{tracker.storeName}</div>
                  <div style={{ fontSize: 12, color: '#c4ad7c', marginTop: 2 }}>{'\u0E23\u0E2B\u0E31\u0E2A'}: {tracker.orderId} • {'\u0E23\u0E27\u0E21'} ฿{(tracker.totalSatang / 100).toFixed(0)}</div>
                  <pre style={{ marginTop: 10, fontSize: 11, whiteSpace: 'pre-wrap', wordBreak: 'break-word', color: '#e4c98e' }}>{tracker.raw}</pre>
                </div>
              ) : (
                <div style={{ color: '#c4ad7c', fontSize: 14 }}>{'\u0E22\u0E31\u0E07\u0E44\u0E21\u0E48\u0E21\u0E35\u0E2D\u0E2D\u0E40\u0E14\u0E2D\u0E23\u0E4C\u0E25\u0E48\u0E32\u0E2A\u0E38\u0E14\u0E43\u0E19\u0E23\u0E2D\u0E1A\u0E19\u0E35\u0E49'}</div>
              )}
            </div>
          </div>
        )}

        <footer style={{ textAlign: 'center', padding: '18px 16px 8px', color: '#d8b468' }}>
          <div style={{ fontSize: 10, letterSpacing: 2.2, textTransform: 'uppercase', color: '#9c8350', marginBottom: 2 }}>
            Developed &amp; Owned
          </div>
          <div style={{ fontFamily: 'var(--font-zaap-script), cursive', fontSize: 28, lineHeight: 1.15, background: 'linear-gradient(90deg, #b8862d 0%, #fff0bd 50%, #d49b38 100%)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
            BY Anuphab Nakkasen
          </div>
        </footer>
      </div>
    </div>
  );
}
'@

[System.IO.File]::WriteAllText("$repo\src\app\page.tsx", $src, $utf8NoBom)
'OK: page.tsx restored cleanly'
