$ErrorActionPreference = 'Continue'
Set-Location 'D:\projects\zaap-platform'
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

$tracked = git ls-files
$targets = @(
  'src\app\api\health\route.ts',
  'src\app\api\orders\route.ts',
  'src\app\layout.tsx',
  'src\lib\supabase\server.ts'
)

foreach ($f in $targets) {
  $slash = $f -replace '\\', '/'
  if ($tracked -contains $slash) {
    git checkout -- $f | Out-Null
  }
  if (Test-Path $f) {
    $raw = [System.IO.File]::ReadAllText("$PWD\$f")
    [System.IO.File]::WriteAllText("$PWD\$f", $raw, $utf8NoBom)
  }
}

$css = @"
@import "tailwindcss";

html, body {
  background: #070707;
  color: #f5efe2;
}
"@
[System.IO.File]::WriteAllText("$PWD\src\app\globals.css", $css, $utf8NoBom)

if (Test-Path '.\fix-page.ps1') {
  powershell -ExecutionPolicy Bypass -File .\fix-page.ps1
}

$feed = @'
export interface MenuProduct {
  id: string;
  name: string;
  description: string;
  priceSatang: number;
  spiceOptions?: string[];
}

export interface MerchantStore {
  id: string;
  name: string;
  category: '\u0E44\u0E01\u0E48\u0E17\u0E2D\u0E14 & \u0E02\u0E2D\u0E07\u0E01\u0E34\u0E19\u0E40\u0E25\u0E48\u0E19' | '\u0E2A\u0E49\u0E21\u0E15\u0E33 & \u0E22\u0E33' | '\u0E08\u0E32\u0E19\u0E14\u0E48\u0E27\u0E19' | '\u0E40\u0E04\u0E23\u0E37\u0E48\u0E2D\u0E07\u0E14\u0E37\u0E48\u0E21';
  badge: string;
  rating: string;
  eta: string;
  deliveryFeeSatang: number;
  promoText: string;
  menu: MenuProduct[];
}

export interface PromoBanner {
  id: string;
  tag: string;
  title: string;
  subtitle: string;
  cta: string;
  merchantId: string;
}

export const PROMO_BANNERS: PromoBanner[] = [
  {
    id: 'p1',
    tag: '\u0E2A\u0E1B\u0E2D\u0E19\u0E40\u0E0B\u0E2D\u0E23\u0E4C',
    title: '\u0E41\u0E0B\u0E1B ZAAP GRAND OPENING \u2022 \u0E25\u0E14\u0E2A\u0E39\u0E07\u0E2A\u0E38\u0E14 50%',
    subtitle: '\u0E14\u0E35\u0E25\u0E04\u0E2D\u0E21\u0E42\u0E1A\u0E44\u0E01\u0E48\u0E01\u0E23\u0E2D\u0E1A & \u0E02\u0E49\u0E32\u0E27\u0E40\u0E2B\u0E19\u0E35\u0E22\u0E27\u0E23\u0E49\u0E2D\u0E19\u0E46 \u0E2A\u0E48\u0E07\u0E44\u0E27\u0E16\u0E36\u0E07\u0E2B\u0E19\u0E49\u0E32\u0E1A\u0E49\u0E32\u0E19',
    cta: '\u0E14\u0E39\u0E23\u0E49\u0E32\u0E19',
    merchantId: 's-crispy',
  },
  {
    id: 'p2',
    tag: '\u0E14\u0E35\u0E25\u0E40\u0E14\u0E47\u0E14',
    title: '\u0E2A\u0E48\u0E07\u0E1F\u0E23\u0E35 0 \u0E1A\u0E32\u0E17 \u0E40\u0E21\u0E37\u0E48\u0E2D\u0E2A\u0E31\u0E48\u0E07\u0E04\u0E23\u0E1A 150.-',
    subtitle: '\u0E40\u0E09\u0E1E\u0E32\u0E30\u0E23\u0E49\u0E32\u0E19\u0E1E\u0E32\u0E23\u0E4C\u0E17\u0E40\u0E19\u0E2D\u0E23\u0E4C\u0E43\u0E19\u0E40\u0E02\u0E15\u0E01\u0E23\u0E38\u0E07\u0E40\u0E17\u0E1E\u0E2F \u0E41\u0E25\u0E30\u0E1B\u0E23\u0E34\u0E21\u0E13\u0E11\u0E25',
    cta: '\u0E2A\u0E31\u0E48\u0E07\u0E40\u0E25\u0E22',
    merchantId: 's-isaan',
  },
];

export const MERCHANTS: MerchantStore[] = [
  {
    id: 's-crispy',
    name: '\u0E01\u0E23\u0E2D\u0E1A\u0E0B\u0E48\u0E32\u0E2A\u0E4C \u0E44\u0E01\u0E48\u0E17\u0E2D\u0E14\u0E1E\u0E32\u0E23\u0E4C\u0E17\u0E40\u0E19\u0E2D\u0E23\u0E4C',
    category: '\u0E44\u0E01\u0E48\u0E17\u0E2D\u0E14 & \u0E02\u0E2D\u0E07\u0E01\u0E34\u0E19\u0E40\u0E25\u0E48\u0E19',
    badge: '\u0E2A\u0E1B\u0E2D\u0E19\u0E40\u0E0B\u0E2D\u0E23\u0E4C \u2022 \u0E22\u0E2D\u0E14\u0E19\u0E34\u0E22\u0E21',
    rating: '4.9',
    eta: '20-30 \u0E19\u0E32\u0E17\u0E35',
    deliveryFeeSatang: 1500,
    promoText: '\u0E04\u0E2D\u0E21\u0E42\u0E1A 6 \u0E0A\u0E34\u0E49\u0E19 \u0E41\u0E16\u0E21\u0E0B\u0E2D\u0E2A\u0E41\u0E0B\u0E1B\u0E1F\u0E23\u0E35',
    menu: [
      { id: 'c1', name: '\u0E40\u0E0B\u0E15\u0E44\u0E01\u0E48\u0E17\u0E2D\u0E14\u0E01\u0E23\u0E2D\u0E1A\u0E0B\u0E48\u0E32\u0E2A\u0E4C 6 \u0E0A\u0E34\u0E49\u0E19', description: '\u0E01\u0E23\u0E2D\u0E1A\u0E19\u0E2D\u0E01\u0E19\u0E38\u0E48\u0E21\u0E43\u0E19 \u0E40\u0E2A\u0E34\u0E23\u0E4C\u0E1F\u0E04\u0E39\u0E48\u0E0B\u0E2D\u0E2A\u0E1E\u0E23\u0E34\u0E01\u0E21\u0E30\u0E19\u0E32\u0E27', priceSatang: 19900, spiceOptions: ['\u0E44\u0E21\u0E48\u0E40\u0E1C\u0E47\u0E14', '\u0E40\u0E1C\u0E47\u0E14\u0E01\u0E25\u0E32\u0E07', '\u0E41\u0E0B\u0E1B\u0E08\u0E31\u0E14'] },
      { id: 'c2', name: '\u0E19\u0E31\u0E01\u0E40\u0E01\u0E47\u0E15\u0E44\u0E01\u0E48\u0E2A\u0E44\u0E1B\u0E0B\u0E35\u0E48 + \u0E21\u0E31\u0E19\u0E1D\u0E23\u0E31\u0E48\u0E07\u0E17\u0E2D\u0E14', description: '\u0E02\u0E2D\u0E07\u0E01\u0E34\u0E19\u0E40\u0E25\u0E48\u0E19\u0E22\u0E2D\u0E14\u0E2E\u0E34\u0E15\u0E2A\u0E33\u0E2B\u0E23\u0E31\u0E1A\u0E41\u0E0A\u0E23\u0E4C', priceSatang: 12900 },
    ],
  },
  {
    id: 's-isaan',
    name: '\u0E04\u0E23\u0E31\u0E27\u0E41\u0E0B\u0E1B\u0E2D\u0E35\u0E2A\u0E32\u0E19',
    category: '\u0E2A\u0E49\u0E21\u0E15\u0E33 & \u0E22\u0E33',
    badge: '\u0E23\u0E49\u0E32\u0E19\u0E41\u0E19\u0E30\u0E19\u0E33',
    rating: '4.8',
    eta: '20-35 \u0E19\u0E32\u0E17\u0E35',
    deliveryFeeSatang: 2500,
    promoText: '\u0E25\u0E14 20% \u0E40\u0E21\u0E19\u0E39\u0E15\u0E33\u0E16\u0E32\u0E14',
    menu: [
      { id: 'i1', name: '\u0E2A\u0E49\u0E21\u0E15\u0E33\u0E1B\u0E39\u0E1B\u0E25\u0E32\u0E23\u0E49\u0E32\u0E17\u0E23\u0E07\u0E40\u0E04\u0E23\u0E37\u0E48\u0E2D\u0E07', description: '\u0E1B\u0E25\u0E32\u0E23\u0E49\u0E32\u0E15\u0E49\u0E21\u0E2A\u0E38\u0E01\u0E2B\u0E2D\u0E21\u0E40\u0E04\u0E23\u0E37\u0E48\u0E2D\u0E07\u0E2A\u0E21\u0E38\u0E19\u0E44\u0E1E\u0E23', priceSatang: 9500, spiceOptions: ['\u0E1E\u0E23\u0E34\u0E01 2 \u0E40\u0E21\u0E47\u0E14', '\u0E1E\u0E23\u0E34\u0E01 5 \u0E40\u0E21\u0E47\u0E14', '\u0E1E\u0E23\u0E34\u0E01 10 \u0E40\u0E21\u0E47\u0E14'] },
      { id: 'i2', name: '\u0E04\u0E2D\u0E2B\u0E21\u0E39\u0E22\u0E48\u0E32\u0E07\u0E16\u0E48\u0E32\u0E19\u0E19\u0E49\u0E33\u0E08\u0E34\u0E49\u0E21\u0E41\u0E08\u0E48\u0E27', description: '\u0E22\u0E48\u0E32\u0E07\u0E40\u0E15\u0E32\u0E16\u0E48\u0E32\u0E19\u0E2B\u0E2D\u0E21\u0E46 \u0E21\u0E31\u0E19\u0E41\u0E17\u0E23\u0E01\u0E01\u0E33\u0E25\u0E31\u0E07\u0E14\u0E35', priceSatang: 16500 },
    ],
  },
  {
    id: 's-wok',
    name: '\u0E1A\u0E49\u0E32\u0E19\u0E1C\u0E31\u0E14\u0E44\u0E1F\u0E41\u0E14\u0E07',
    category: '\u0E08\u0E32\u0E19\u0E14\u0E48\u0E27\u0E19',
    badge: '\u0E2A\u0E48\u0E07\u0E44\u0E27',
    rating: '4.8',
    eta: '15-25 \u0E19\u0E32\u0E17\u0E35',
    deliveryFeeSatang: 2000,
    promoText: '\u0E41\u0E16\u0E21\u0E44\u0E02\u0E48\u0E14\u0E32\u0E27\u0E40\u0E21\u0E37\u0E48\u0E2D\u0E2A\u0E31\u0E48\u0E07\u0E04\u0E23\u0E1A 200.-',
    menu: [
      { id: 'w1', name: '\u0E02\u0E49\u0E32\u0E27\u0E01\u0E30\u0E40\u0E1E\u0E23\u0E32\u0E40\u0E19\u0E37\u0E49\u0E2D\u0E27\u0E32\u0E01\u0E34\u0E27\u0E44\u0E02\u0E48\u0E14\u0E2D\u0E07', description: '\u0E1C\u0E31\u0E14\u0E41\u0E2B\u0E49\u0E07\u0E2B\u0E2D\u0E21\u0E43\u0E1A\u0E01\u0E30\u0E40\u0E1E\u0E23\u0E32\u0E41\u0E17\u0E49', priceSatang: 22000, spiceOptions: ['\u0E40\u0E1C\u0E47\u0E14\u0E19\u0E49\u0E2D\u0E22', '\u0E40\u0E1C\u0E47\u0E14\u0E08\u0E31\u0E14'] },
      { id: 'w2', name: '\u0E02\u0E49\u0E32\u0E27\u0E2B\u0E21\u0E39\u0E01\u0E23\u0E2D\u0E1A\u0E04\u0E31\u0E48\u0E27\u0E1E\u0E23\u0E34\u0E01\u0E40\u0E01\u0E25\u0E37\u0E2D', description: '\u0E2B\u0E19\u0E31\u0E07\u0E01\u0E23\u0E2D\u0E1A\u0E1F\u0E39 \u0E40\u0E2A\u0E34\u0E23\u0E4C\u0E1F\u0E1E\u0E23\u0E49\u0E2D\u0E21\u0E0B\u0E38\u0E1B\u0E43\u0E2A', priceSatang: 14500 },
    ],
  },
];
'@
[System.IO.File]::WriteAllText("$PWD\src\data\zaap-feed.ts", $feed, $utf8NoBom)

Remove-Item -Recurse -Force .next\dev -ErrorAction SilentlyContinue
'OK: all restored, starting dev server on :3000'
npm run dev
