'use client';

import { useState } from 'react';

type ServiceKey = 'food' | 'ride' | 'express' | 'parcel' | 'moving' | 'mart';
type NavTab = 'home' | 'history' | 'chat' | 'alerts' | 'account';

interface ServiceCard {
  key: ServiceKey;
  label: string;
  accent: 'orange' | 'gold';
}

const SERVICES: ServiceCard[] = [
  { key: 'food', label: 'อาหาร', accent: 'orange' },
  { key: 'ride', label: 'เรียกรถ', accent: 'gold' },
  { key: 'express', label: 'ส่งของ', accent: 'gold' },
  { key: 'parcel', label: 'พัสดุ', accent: 'gold' },
  { key: 'moving', label: 'ย้ายบ้าน', accent: 'orange' },
  { key: 'mart', label: 'ร้านสะดวกซื้อ', accent: 'gold' },
];

const FOOD_ITEMS = [
  { id: 'm1', name: 'ส้มตำปูปลาร้าทรงเครื่อง', shop: 'ครัวแซปอีสาน', priceSatang: 9500 },
  { id: 'm2', name: 'คอหมูย่างถ่านน้ำจิ้มแจ่ว', shop: 'ครัวแซปอีสาน', priceSatang: 16500 },
  { id: 'm3', name: 'ข้าวกะเพราเนื้อวากิวไข่ดอง', shop: 'บ้านผัดไฟแดง', priceSatang: 22000 },
];

function ServiceIcon({ kind, accent }: { kind: ServiceKey; accent: 'orange' | 'gold' }) {
  const stroke = accent === 'orange' ? '#ff6a1a' : '#e4b457';
  const common = { width: 58, height: 58, viewBox: '0 0 64 64', fill: 'none' };
  switch (kind) {
    case 'food':
      return (
        <svg {...common}>
          <path d="M22 14c0-3 3-4 3-7M32 14c0-3 3-4 3-7M42 14c0-3 3-4 3-7" stroke={stroke} strokeWidth="2.4" strokeLinecap="round" />
          <path d="M14 34h36c0 10-7 16-18 16S14 44 14 34Z" stroke={stroke} strokeWidth="2.6" strokeLinejoin="round" />
          <path d="M11 34h42M24 50h16" stroke={stroke} strokeWidth="2.6" strokeLinecap="round" />
        </svg>
      );
    case 'ride':
      return (
        <svg {...common}>
          <path d="M25 18h14l2 6H23l2-6ZM12 36l4-12h32l4 12v10H12V36Z" stroke={stroke} strokeWidth="2.5" strokeLinejoin="round" />
          <circle cx="20" cy="46" r="4.5" fill="#12100c" stroke={stroke} strokeWidth="2.5" />
          <circle cx="44" cy="46" r="4.5" fill="#12100c" stroke={stroke} strokeWidth="2.5" />
        </svg>
      );
    case 'express':
      return (
        <svg {...common}>
          <path d="M22 20h26v24H22V20Z" stroke={stroke} strokeWidth="2.5" strokeLinejoin="round" />
          <path d="M22 28h26M8 28h10M11 36h7M6 44h12" stroke={stroke} strokeWidth="2.5" strokeLinecap="round" />
        </svg>
      );
    case 'parcel':
      return (
        <svg {...common}>
          <path d="M16 20h32v28H16V20ZM16 28h32M28 20v8" stroke={stroke} strokeWidth="2.5" strokeLinejoin="round" />
          <circle cx="46" cy="46" r="8" fill="#12100c" stroke={stroke} strokeWidth="2.4" />
          <path d="M42.5 46l2.3 2.3 4.8-4.8" stroke={stroke} strokeWidth="2.4" strokeLinecap="round" strokeLinejoin="round" />
        </svg>
      );
    case 'moving':
      return (
        <svg {...common}>
          <path d="M14 22h24v22H14V22ZM38 29h10l6 7v8H38V29Z" stroke={stroke} strokeWidth="2.5" strokeLinejoin="round" />
          <path d="M5 31h6M7 38h4" stroke={stroke} strokeWidth="2.5" strokeLinecap="round" />
          <circle cx="22" cy="46" r="4.5" fill="#12100c" stroke={stroke} strokeWidth="2.5" />
          <circle cx="46" cy="46" r="4.5" fill="#12100c" stroke={stroke} strokeWidth="2.5" />
        </svg>
      );
    case 'mart':
      return (
        <svg {...common}>
          <path d="M14 24h36v26H14V24ZM12 24l4-10h32l4 10" stroke={stroke} strokeWidth="2.5" strokeLinejoin="round" />
          <path d="M22 50V36h10v14M38 35h10l-2 9h-7" stroke={stroke} strokeWidth="2.4" strokeLinejoin="round" />
        </svg>
      );
  }
}

export default function HomePage() {
  const [city, setCity] = useState('กรุงเทพมหานคร');
  const [search, setSearch] = useState('');
  const [tab, setTab] = useState<NavTab>('home');
  const [logoMissing, setLogoMissing] = useState(false);
  const [orderOpen, setOrderOpen] = useState(false);
  const [selectedId, setSelectedId] = useState('m1');
  const [token, setToken] = useState('');
  const [orderResult, setOrderResult] = useState<string | null>(null);
  const [sending, setSending] = useState(false);
  const [couponClaimed, setCouponClaimed] = useState(false);

  async function submitOrder() {
    const item = FOOD_ITEMS.find((x) => x.id === selectedId) ?? FOOD_ITEMS[0];
    setSending(true);
    setOrderResult(null);
    try {
      const key = `zaap-${Date.now()}`;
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
          delivery_fee_satang: 2500,
          items: [{ item_name: item.name, unit_price_satang: item.priceSatang, quantity: 1 }],
        }),
      });
      const json = await res.json();
      setOrderResult(`HTTP ${res.status} • ${JSON.stringify(json)}`);
    } catch (e) {
      setOrderResult(e instanceof Error ? e.message : 'เกิดข้อผิดพลาด');
    } finally {
      setSending(false);
    }
  }

  const goldBorder = '1px solid rgba(217, 164, 67, 0.52)';
  const cardBg = 'linear-gradient(180deg, rgba(35, 27, 14, 0.92) 0%, rgba(16, 14, 11, 0.98) 100%)';

  return (
    <div style={{ minHeight: '100vh', background: '#070707', color: '#f5efe2', fontFamily: 'system-ui, -apple-system, sans-serif', display: 'flex', justifyContent: 'center' }}>
      <div style={{ width: '100%', maxWidth: 460, minHeight: '100vh', background: 'radial-gradient(circle at 50% 14%, rgba(212,155,55,0.14), transparent 48%), #080808', position: 'relative', paddingBottom: 122, borderLeft: '1px solid #1b1710', borderRight: '1px solid #1b1710' }}>
        <header style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '16px 18px 8px' }}>
          <button
            onClick={() => setCity((c) => (c === 'กรุงเทพมหานคร' ? 'นนทบุรี' : c === 'นนทบุรี' ? 'เชียงใหม่' : 'กรุงเทพมหานคร'))}
            style={{ display: 'flex', alignItems: 'center', gap: 8, padding: '8px 14px', borderRadius: 12, background: '#12100c', border: goldBorder, color: '#f3d48c', fontSize: 14, fontWeight: 600, cursor: 'pointer' }}
          >
            <span style={{ color: '#ff6a1a' }}>●</span>
            <span>{city}</span>
            <span style={{ opacity: 0.8 }}>⌄</span>
          </button>

          <div style={{ display: 'flex', alignItems: 'center', gap: 14, fontSize: 20, color: '#e5be6b' }}>
            <button onClick={() => document.getElementById('zaap-search')?.focus()} aria-label="ค้นหา" style={{ background: 'none', border: 0, color: 'inherit', fontSize: 20, cursor: 'pointer' }}>⌕</button>
            <button onClick={() => setTab('alerts')} aria-label="แจ้งเตือน" style={{ background: 'none', border: 0, color: 'inherit', fontSize: 20, cursor: 'pointer' }}>🔔</button>
          </div>
        </header>

        <section style={{ textAlign: 'center', padding: '8px 18px 14px' }}>
          {!logoMissing ? (
            <img
              src="/logo-zaap.png"
              alt="แซป ZAAP"
              onError={() => setLogoMissing(true)}
              style={{ maxWidth: 250, height: 'auto', margin: '0 auto 6px', display: 'block', filter: 'drop-shadow(0 8px 24px rgba(255,106,26,0.22))' }}
            />
          ) : (
            <div style={{ margin: '4px auto 8px' }}>
              <div style={{ fontSize: 54, fontWeight: 900, lineHeight: 1, fontStyle: 'italic', background: 'linear-gradient(180deg, #fff3c4 0%, #e3ad44 52%, #9a5b13 100%)', WebkitBackgroundClip: 'text', WebkitTextFillColor: 'transparent' }}>
                แซป
              </div>
              <div style={{ fontSize: 26, fontWeight: 900, letterSpacing: 3, color: '#ff7b29', marginTop: -4 }}>
                ZAAP
              </div>
            </div>
          )}
          <div style={{ fontSize: 15, fontWeight: 600, color: '#f3e5c3', letterSpacing: 0.2 }}>
            สั่งไว อร่อยถึงบ้าน • บริการครบวงจร
          </div>
        </section>

        <div style={{ padding: '0 18px 12px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 10, padding: '12px 16px', borderRadius: 16, background: '#12100c', border: goldBorder }}>
            <span style={{ color: '#e5be6b', fontSize: 18 }}>⌕</span>
            <input
              id="zaap-search"
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="ค้นหาอาหาร บริการ หรือร้านค้า..."
              style={{ flex: 1, background: 'transparent', border: 0, outline: 'none', color: '#fff4dc', fontSize: 15 }}
            />
            <span style={{ color: '#e5be6b', fontSize: 16 }}>🎙</span>
            <span style={{ color: '#e5be6b', fontSize: 16 }}>⚙</span>
          </div>
        </div>

        <div style={{ padding: '0 18px 18px' }}>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', gap: 10, padding: '12px 14px', borderRadius: 16, background: cardBg, border: goldBorder }}>
            <div style={{ minWidth: 0 }}>
              <div style={{ fontSize: 13.5, fontWeight: 700, color: '#f9e3a8', whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>
                แซป ZAAP GRAND OPENING • ส่วนลดสูงสุด 50%
              </div>
              <div style={{ fontSize: 11, color: '#c4ad7c', marginTop: 2 }}>
                {search ? `กำลังค้นหา: ${search}` : 'ส่งไวทั่วพื้นที่ • กดสั่งได้ทันที'}
              </div>
            </div>
            <button
              onClick={() => setOrderOpen(true)}
              style={{ flexShrink: 0, padding: '9px 16px', borderRadius: 12, border: '1px solid #ffd27d', background: 'linear-gradient(180deg, #ff8b2b 0%, #d45208 100%)', color: '#fff', fontWeight: 800, fontSize: 14, cursor: 'pointer' }}
            >
              สั่งเลย
            </button>
          </div>
        </div>

        <section style={{ padding: '0 18px' }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 12 }}>
            <h1 style={{ margin: 0, fontSize: 20, fontWeight: 800, color: '#f7e5b7' }}>บริการหลัก</h1>
            <span style={{ color: '#ff7b29', fontSize: 16 }}>⚡</span>
          </div>

          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 12 }}>
            {SERVICES.map((svc) => (
              <button
                key={svc.key}
                onClick={() => {
                  if (svc.key === 'food') setOrderOpen(true);
                  else setOrderResult(`โหมด ${svc.label} กำลังเปิดให้บริการเร็วๆ นี้`);
                }}
                style={{ background: cardBg, border: goldBorder, borderRadius: 18, padding: '18px 8px 14px', display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 10, cursor: 'pointer' }}
              >
                <ServiceIcon kind={svc.key} accent={svc.accent} />
                <span style={{ fontSize: 15, fontWeight: 700, color: '#f4e4bf' }}>{svc.label}</span>
              </button>
            ))}
          </div>
        </section>

        <div style={{ position: 'fixed', left: '50%', transform: 'translateX(-50%)', bottom: 68, width: '100%', maxWidth: 460, padding: '0 14px', boxSizing: 'border-box', zIndex: 20 }}>
          <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', padding: '10px 14px', borderRadius: 14, background: 'linear-gradient(90deg, #1b150c 0%, #2c1d0d 55%, #1b150c 100%)', border: goldBorder }}>
            <span style={{ fontSize: 14, fontWeight: 600, color: '#f6dfa4' }}>
              {couponClaimed ? 'รับคูปองส่งฟรีเรียบร้อยแล้ว ✓' : 'คูปองส่งฟรีในพื้นที่ของคุณ'}
            </span>
            <button
              onClick={() => setCouponClaimed(true)}
              style={{ padding: '7px 14px', borderRadius: 10, border: 0, background: 'linear-gradient(90deg, #ff7a1a 0%, #ff4d00 100%)', color: '#fff', fontWeight: 800, fontSize: 13, cursor: 'pointer' }}
            >
              {couponClaimed ? 'ใช้งานแล้ว' : 'กดรับเลย →'}
            </button>
          </div>
        </div>

        <nav style={{ position: 'fixed', left: '50%', transform: 'translateX(-50%)', bottom: 0, width: '100%', maxWidth: 460, height: 66, background: '#0c0b09', borderTop: '1px solid #2b2214', display: 'grid', gridTemplateColumns: 'repeat(5, 1fr)', zIndex: 30 }}>
          {(
            [
              ['home', 'หน้าแรก', '⌂'],
              ['history', 'ประวัติ', '◷'],
              ['chat', 'แชท', '💬'],
              ['alerts', 'แจ้งเตือน', '🔔'],
              ['account', 'บัญชี', '👤'],
            ] as const
          ).map(([key, label, icon]) => {
            const active = tab === key;
            return (
              <button
                key={key}
                onClick={() => setTab(key)}
                style={{ background: 'none', border: 0, color: active ? '#ff7b29' : '#d6be8a', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 2, fontSize: 11, fontWeight: active ? 700 : 500, cursor: 'pointer' }}
              >
                <span style={{ fontSize: 19 }}>{icon}</span>
                <span>{label}</span>
              </button>
            );
          })}
        </nav>

        {orderOpen && (
          <div style={{ position: 'fixed', inset: 0, background: 'rgba(0,0,0,0.75)', display: 'flex', alignItems: 'flex-end', justifyContent: 'center', zIndex: 50 }}>
            <div style={{ width: '100%', maxWidth: 460, background: '#12100d', borderTopLeftRadius: 22, borderTopRightRadius: 22, border: goldBorder, padding: 20 }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 14 }}>
                <strong style={{ fontSize: 17, color: '#f7e5b7' }}>สั่งอาหาร • แซป ZAAP</strong>
                <button onClick={() => setOrderOpen(false)} style={{ background: 'none', border: 0, color: '#d6be8a', fontSize: 20, cursor: 'pointer' }}>✕</button>
              </div>
              <div style={{ display: 'grid', gap: 8, marginBottom: 12 }}>
                {FOOD_ITEMS.map((m) => (
                  <button
                    key={m.id}
                    onClick={() => setSelectedId(m.id)}
                    style={{ display: 'flex', justifyContent: 'space-between', padding: '10px 12px', borderRadius: 12, border: selectedId === m.id ? '1px solid #ff7b29' : '1px solid #2b2316', background: '#19150f', color: '#fff4dc', cursor: 'pointer' }}
                  >
                    <span>{m.name}</span>
                    <strong>฿{m.priceSatang / 100}</strong>
                  </button>
                ))}
              </div>
              <input
                value={token}
                onChange={(e) => setToken(e.target.value)}
                placeholder="Bearer token (ถ้าจะยิง POST /api/orders จริง)"
                style={{ width: '100%', boxSizing: 'border-box', padding: '10px 12px', borderRadius: 10, border: '1px solid #352b1a', background: '#090807', color: '#fff', marginBottom: 10 }}
              />
              <button
                disabled={sending}
                onClick={submitOrder}
                style={{ width: '100%', padding: 12, borderRadius: 12, border: 0, background: 'linear-gradient(90deg, #ff7a1a 0%, #d45208 100%)', color: '#fff', fontWeight: 800, cursor: 'pointer' }}
              >
                {sending ? 'กำลังส่ง...' : 'ยืนยันออเดอร์'}
              </button>
              {orderResult && (
                <pre style={{ marginTop: 10, padding: 10, borderRadius: 10, background: '#090807', color: '#f3d48c', fontSize: 11, whiteSpace: 'pre-wrap', wordBreak: 'break-word' }}>
                  {orderResult}
                </pre>
              )}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}