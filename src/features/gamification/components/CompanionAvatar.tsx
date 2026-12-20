import { useId, type ReactNode } from 'react';
import { cn } from '@/lib/utils';
import { COMPANION_STAGES, COMPANIONS } from '../companions';
import { OutfitBackground, OutfitGlasses, OutfitHat, OutfitNeck } from './CompanionOutfitParts';
import { COLOR_PALETTES, type CompanionOutfit } from '../wardrobe';
import type { CompanionKind } from '../services/gamificationService';

/*
 * Nhân vật đồng hành phong cách chibi: đầu to, mắt to long lanh, má hồng.
 * Cấp 2 khăn quàng · Cấp 3 băng đô · Cấp 4 áo choàng · Cấp 5 vương miện · Cấp 6 hào quang.
 * Đồ trong tủ (mũ / đồ đeo cổ) thay cho phụ kiện theo cấp ở cùng vị trí.
 */

interface Look {
  head: string;
  body: string;
  belly: string;
  line: string;
  accent: string;
}

const LOOKS: Record<CompanionKind, Look> = {
  panda: { head: '#ffffff', body: '#ffffff', belly: '#f1f5f9', line: '#1f2937', accent: '#1f2937' },
  capy: { head: '#c08b5c', body: '#b07a4c', belly: '#e7c49f', line: '#5b3a1e', accent: '#fb923c' },
  duck: { head: '#fde047', body: '#facc15', belly: '#fef9c3', line: '#a16207', accent: '#fb923c' },
  bunny: { head: '#fff7fb', body: '#fdf2f8', belly: '#ffffff', line: '#9d4b73', accent: '#f9a8d4' },
  code: { head: '#c4b5fd', body: '#a78bfa', belly: '#ede9fe', line: '#4c1d95', accent: '#f9a8d4' },
  byte: { head: '#d6a36a', body: '#b7793d', belly: '#f6e2c4', line: '#5b3714', accent: '#f59e0b' },
  bit: { head: '#bfdbfe', body: '#93c5fd', belly: '#e0f2fe', line: '#1e3a8a', accent: '#22d3ee' },
  pixel: { head: '#86efac', body: '#4ade80', belly: '#dcfce7', line: '#166534', accent: '#facc15' },
  unicorn: { head: '#fffafc', body: '#fdf4ff', belly: '#ffffff', line: '#a21caf', accent: '#f0abfc' },
  axolotl: { head: '#fbcfe8', body: '#f9a8d4', belly: '#fdf2f8', line: '#be185d', accent: '#e879f9' },
  fox: { head: '#fdba74', body: '#fb923c', belly: '#fff7ed', line: '#9a3412', accent: '#ffffff' },
  penguin: { head: '#334155', body: '#1e293b', belly: '#f8fafc', line: '#0f172a', accent: '#fb923c' },
};

const HEAD = { cx: 60, cy: 56, rx: 34, ry: 30 };

function Eyes({ kind, l }: { kind: CompanionKind; l: Look }) {
  if (kind === 'capy') {
    // Mắt lim dim, rất "chill"
    return (
      <g stroke={l.line} strokeWidth="3" strokeLinecap="round" fill="none">
        <path d="M40 56 Q46 52 52 56" />
        <path d="M68 56 Q74 52 80 56" />
      </g>
    );
  }
  if (kind === 'bit') {
    return (
      <g>
        <rect x="34" y="42" width="52" height="30" rx="12" fill="#0f172a" />
        <path d="M42 58 q5 -8 10 0" stroke="#67e8f9" strokeWidth="3.5" fill="none" strokeLinecap="round" />
        <path d="M68 58 q5 -8 10 0" stroke="#67e8f9" strokeWidth="3.5" fill="none" strokeLinecap="round" />
      </g>
    );
  }
  return (
    <g>
      {kind === 'panda' && (
        <g fill="#1f2937">
          <ellipse cx="45" cy="56" rx="10" ry="12" transform="rotate(-20 45 56)" />
          <ellipse cx="75" cy="56" rx="10" ry="12" transform="rotate(20 75 56)" />
        </g>
      )}
      {kind === 'penguin' && <ellipse cx="60" cy="62" rx="26" ry="21" fill="#f8fafc" />}
      {kind === 'fox' && (
        <g fill="#fff7ed">
          <path d="M28 62 Q44 58 56 76 Q40 80 28 62 Z" />
          <path d="M92 62 Q76 58 64 76 Q80 80 92 62 Z" />
        </g>
      )}
      {kind === 'byte' && (
        <g fill="#fff" stroke={l.line} strokeWidth="2">
          <circle cx="45" cy="55" r="13" />
          <circle cx="75" cy="55" r="13" />
        </g>
      )}
      <g fill={kind === 'panda' ? '#ffffff' : '#1e1b2e'}>
        <ellipse cx="45" cy="56" rx="6.5" ry="7.5" />
        <ellipse cx="75" cy="56" rx="6.5" ry="7.5" />
      </g>
      {kind === 'panda' && (
        <g fill="#1e1b2e">
          <circle cx="45.5" cy="57" r="4.2" />
          <circle cx="75.5" cy="57" r="4.2" />
        </g>
      )}
      <g fill="#fff">
        <circle cx="47.5" cy="53" r="2.6" />
        <circle cx="77.5" cy="53" r="2.6" />
        <circle cx="43" cy="59" r="1.2" />
        <circle cx="73" cy="59" r="1.2" />
      </g>
    </g>
  );
}

function Mouth({ kind, l }: { kind: CompanionKind; l: Look }) {
  switch (kind) {
    case 'duck':
      return (
        <g>
          <ellipse cx="60" cy="70" rx="12" ry="6.5" fill="#fb923c" stroke="#c2410c" strokeWidth="1.5" />
          <path d="M50 70 Q60 74 70 70" stroke="#c2410c" strokeWidth="1.5" fill="none" />
        </g>
      );
    case 'penguin':
      return <path d="M54 68 L66 68 L60 76 Z" fill="#fb923c" stroke="#c2410c" strokeWidth="1.5" strokeLinejoin="round" />;
    case 'fox':
      return (
        <g>
          <ellipse cx="60" cy="69" rx="3.5" ry="2.6" fill="#1f2937" />
          <path d="M54 73 Q57 76 60 73 Q63 76 66 73" stroke={l.line} strokeWidth="1.8" fill="none" strokeLinecap="round" />
        </g>
      );
    case 'axolotl':
      return <path d="M46 69 Q60 80 74 69" stroke={l.line} strokeWidth="2.4" fill="#f472b6" strokeLinecap="round" />;
    case 'byte':
      return <path d="M55 66 L65 66 L60 74 Z" fill="#f59e0b" stroke={l.line} strokeWidth="1.5" strokeLinejoin="round" />;
    case 'capy':
      return (
        <g>
          <ellipse cx="60" cy="69" rx="16" ry="11" fill="#9a6a40" />
          <ellipse cx="54" cy="66" rx="2" ry="1.4" fill={l.line} />
          <ellipse cx="66" cy="66" rx="2" ry="1.4" fill={l.line} />
          <path d="M55 72 Q60 75 65 72" stroke={l.line} strokeWidth="2" fill="none" strokeLinecap="round" />
        </g>
      );
    case 'bunny':
      return (
        <g>
          <path d="M57 66 L60 69 L63 66 Z" fill="#f472b6" />
          <path d="M54 70 Q57 73 60 70 Q63 73 66 70" stroke={l.line} strokeWidth="1.8" fill="none" strokeLinecap="round" />
          <rect x="57.5" y="70.5" width="5" height="4.5" rx="1" fill="#fff" stroke={l.line} strokeWidth="1" />
        </g>
      );
    case 'code':
      return (
        <g stroke={l.line} strokeWidth="1.8" fill="none" strokeLinecap="round">
          <path d="M57 66 L60 68.5 L63 66" fill="#f9a8d4" />
          <path d="M54 70 Q57 73 60 70 Q63 73 66 70" />
          <line x1="28" y1="64" x2="40" y2="66" />
          <line x1="28" y1="70" x2="40" y2="69" />
          <line x1="92" y1="64" x2="80" y2="66" />
          <line x1="92" y1="70" x2="80" y2="69" />
        </g>
      );
    case 'bit':
      return <path d="M52 66 Q60 72 68 66" stroke="#67e8f9" strokeWidth="3" fill="none" strokeLinecap="round" />;
    default:
      return (
        <path d="M54 69 Q57 73 60 69 Q63 73 66 69" stroke={l.line} strokeWidth="2.2" fill="none" strokeLinecap="round" />
      );
  }
}

/** Tai, sừng, ăng-ten… vẽ sau đầu */
function BackTop({ kind, l }: { kind: CompanionKind; l: Look }): ReactNode {
  switch (kind) {
    case 'panda':
      return (
        <g fill="#1f2937">
          <circle cx="32" cy="32" r="11" />
          <circle cx="88" cy="32" r="11" />
        </g>
      );
    case 'capy':
      return (
        <g fill="#9a6a40">
          <ellipse cx="34" cy="34" rx="7" ry="6" />
          <ellipse cx="86" cy="34" rx="7" ry="6" />
        </g>
      );
    case 'bunny':
      return (
        <g stroke={l.line} strokeWidth="2">
          <ellipse cx="45" cy="18" rx="9" ry="22" fill={l.head} transform="rotate(-10 45 18)" />
          <ellipse cx="75" cy="18" rx="9" ry="22" fill={l.head} transform="rotate(10 75 18)" />
          <ellipse cx="45" cy="19" rx="4.5" ry="15" fill="#fbcfe8" stroke="none" transform="rotate(-10 45 19)" />
          <ellipse cx="75" cy="19" rx="4.5" ry="15" fill="#fbcfe8" stroke="none" transform="rotate(10 75 19)" />
        </g>
      );
    case 'code':
      return (
        <g fill={l.head} stroke={l.line} strokeWidth="2" strokeLinejoin="round">
          <path d="M30 42 L30 16 L52 30 Z" />
          <path d="M90 42 L90 16 L68 30 Z" />
          <path d="M34 36 L34 23 L45 30 Z" fill="#fbcfe8" stroke="none" />
          <path d="M86 36 L86 23 L75 30 Z" fill="#fbcfe8" stroke="none" />
        </g>
      );
    case 'byte':
      return (
        <g fill="#8a5527">
          <path d="M32 40 L28 18 L48 30 Z" />
          <path d="M88 40 L92 18 L72 30 Z" />
        </g>
      );
    case 'bit':
      return (
        <g>
          <line x1="60" y1="28" x2="60" y2="14" stroke={l.line} strokeWidth="3" strokeLinecap="round" />
          <path d="M60 15 c-3 -5 -9 -2 -6 3 l6 5 6 -5 c3 -5 -3 -8 -6 -3z" fill="#f472b6" />
          <rect x="20" y="48" width="8" height="16" rx="3" fill="#60a5fa" />
          <rect x="92" y="48" width="8" height="16" rx="3" fill="#60a5fa" />
        </g>
      );
    case 'unicorn':
      return (
        <g>
          <circle cx="40" cy="30" r="9" fill="#f9a8d4" />
          <circle cx="52" cy="25" r="9" fill="#c4b5fd" />
          <circle cx="66" cy="25" r="9" fill="#93c5fd" />
          <circle cx="79" cy="30" r="9" fill="#86efac" />
          <circle cx="88" cy="42" r="8" fill="#fde68a" />
          <g fill={l.head} stroke={l.line} strokeWidth="2" strokeLinejoin="round">
            <path d="M32 42 L30 22 L46 32 Z" />
            <path d="M88 42 L90 22 L74 32 Z" />
          </g>
        </g>
      );
    case 'axolotl':
      return (
        <g stroke="#be185d" strokeWidth="1.5" fill="#e879f9" strokeLinejoin="round">
          <path d="M28 46 Q12 36 14 30 Q22 34 30 42 Z" />
          <path d="M26 56 Q8 54 8 47 Q18 48 28 52 Z" />
          <path d="M28 66 Q12 72 10 66 Q18 62 28 62 Z" />
          <path d="M92 46 Q108 36 106 30 Q98 34 90 42 Z" />
          <path d="M94 56 Q112 54 112 47 Q102 48 92 52 Z" />
          <path d="M92 66 Q108 72 110 66 Q102 62 92 62 Z" />
        </g>
      );
    case 'fox':
      return (
        <g strokeLinejoin="round">
          <path d="M30 44 L26 14 L52 32 Z" fill={l.head} stroke={l.line} strokeWidth="2" />
          <path d="M90 44 L94 14 L68 32 Z" fill={l.head} stroke={l.line} strokeWidth="2" />
          <path d="M29 22 L27 14 L35 19 Z" fill="#1f2937" />
          <path d="M91 22 L93 14 L85 19 Z" fill="#1f2937" />
        </g>
      );
    case 'penguin':
      return null;
    case 'pixel':
      return (
        <g fill="#fde68a" stroke="#a16207" strokeWidth="1.5" strokeLinejoin="round">
          <path d="M40 34 L34 14 L50 28 Z" />
          <path d="M80 34 L86 14 L70 28 Z" />
        </g>
      );
    default:
      return null;
  }
}

/** Chi tiết vẽ trước đầu (tóc vịt, quả cam của Capy…) */
function FrontTop({ kind }: { kind: CompanionKind }): ReactNode {
  if (kind === 'duck') {
    return (
      <g stroke="#a16207" strokeWidth="2.5" fill="none" strokeLinecap="round">
        <path d="M58 28 q-4 -8 2 -12" />
        <path d="M62 28 q2 -9 8 -10" />
      </g>
    );
  }
  if (kind === 'capy') {
    return (
      <g>
        <circle cx="60" cy="24" r="8" fill="#fb923c" stroke="#c2410c" strokeWidth="1.5" />
        <path d="M60 16 q4 -5 9 -3 q-3 4 -9 3z" fill="#22c55e" />
      </g>
    );
  }
  if (kind === 'unicorn') {
    return (
      <g>
        <path d="M54 30 L60 4 L66 30 Z" fill="#fde047" stroke="#ca8a04" strokeWidth="1.5" strokeLinejoin="round" />
        <path d="M56 22 L64 19 M57 14 L63 12" stroke="#ca8a04" strokeWidth="1.2" />
      </g>
    );
  }
  if (kind === 'byte') {
    return (
      <g stroke="#1f2937" strokeWidth="1.5" fill="none">
        <line x1="58" y1="55" x2="62" y2="55" />
      </g>
    );
  }
  return null;
}

function Arms({ kind, l }: { kind: CompanionKind; l: Look }) {
  const fill = kind === 'panda' ? '#1f2937' : kind === 'capy' ? '#9a6a40' : l.body;
  if (kind === 'duck' || kind === 'byte' || kind === 'penguin') {
    // Đôi cánh nhỏ
    return (
      <g fill={kind === 'duck' ? '#fbbf24' : kind === 'penguin' ? l.body : '#8a5527'} stroke={l.line} strokeWidth="1.5">
        <path d="M34 92 Q22 96 26 106 Q34 104 38 98 Z" />
        <path d="M86 92 Q98 96 94 106 Q86 104 82 98 Z" />
      </g>
    );
  }
  return (
    <g fill={fill} stroke={l.line} strokeWidth="1.5">
      <ellipse cx="36" cy="96" rx="7" ry="9" transform="rotate(25 36 96)" />
      <ellipse cx="84" cy="96" rx="7" ry="9" transform="rotate(-25 84 96)" />
    </g>
  );
}

function Accessories({ stage, hideHead, hideNeck }: { stage: number; hideHead: boolean; hideNeck: boolean }) {
  return (
    <g>
      {stage >= 2 && !hideNeck && (
        <g>
          <path d="M36 82 Q60 92 84 82 L83 89 Q60 99 37 89 Z" fill="#ef4444" stroke="#991b1b" strokeWidth="1.5" />
          <path d="M74 88 L80 102 L72 100 Z" fill="#ef4444" stroke="#991b1b" strokeWidth="1.2" />
        </g>
      )}
      {stage >= 3 && stage < 5 && !hideHead && (
        <g>
          <path d="M28 44 Q60 30 92 44 L92 50 Q60 36 28 50 Z" fill="#2563eb" />
          <circle cx="60" cy="37" r="3.5" fill="#facc15" />
        </g>
      )}
      {stage >= 5 && !hideHead && (
        <g>
          <path
            d="M42 30 L45 14 L53 24 L60 10 L67 24 L75 14 L78 30 Z"
            fill="#facc15"
            stroke="#a16207"
            strokeWidth="1.5"
            strokeLinejoin="round"
          />
          <circle cx="60" cy="19" r="2.5" fill="#ef4444" />
        </g>
      )}
    </g>
  );
}

interface CompanionAvatarProps {
  kind: CompanionKind;
  /** Cấp độ của học sinh (1–6) quyết định hình dạng tiến hoá */
  level: number;
  size?: number;
  className?: string;
  animated?: boolean;
  /** Đồ đang mặc (đã lọc theo cấp ở nơi gọi); bỏ trống = không mặc gì */
  outfit?: CompanionOutfit;
}

export function CompanionAvatar({
  kind,
  level,
  size = 96,
  className,
  animated = false,
  outfit,
}: CompanionAvatarProps) {
  const uid = useId().replace(/:/g, '');
  const auraId = `aura-${uid}`;
  const rainbowId = `rainbow-${uid}`;
  const base = LOOKS[kind] ?? LOOKS.bit;
  const palette = outfit?.color ? COLOR_PALETTES[outfit.color] : undefined;
  const fixRainbow = (c: string) => c.replace('url(#RAINBOW)', `url(#${rainbowId})`);
  // Gấu trúc giữ mảng đen, chim cánh cụt giữ mặt trắng: chỉ đổi phần lông màu
  const l: Look = palette
    ? {
        ...base,
        head: fixRainbow(palette.head),
        body: fixRainbow(palette.body),
        belly: palette.belly,
        line: palette.line,
      }
    : base;
  const stage = Math.min(6, Math.max(1, Math.round(level)));
  const scale = 0.84 + stage * 0.025;
  const info = COMPANIONS[kind] ?? COMPANIONS.bit;

  return (
    <svg
      viewBox="0 0 120 120"
      width={size}
      height={size}
      className={cn(animated && 'companion-bob', className)}
      role="img"
      aria-label={`${info.species} ${info.name} — ${COMPANION_STAGES[stage - 1]}`}
    >
      <defs>
        <radialGradient id={auraId}>
          <stop offset="55%" stopColor="#fde68a" stopOpacity="0.9" />
          <stop offset="100%" stopColor="#fde68a" stopOpacity="0" />
        </radialGradient>
        <linearGradient id={rainbowId} x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stopColor="#fca5a5" />
          <stop offset="25%" stopColor="#fde68a" />
          <stop offset="50%" stopColor="#86efac" />
          <stop offset="75%" stopColor="#93c5fd" />
          <stop offset="100%" stopColor="#d8b4fe" />
        </linearGradient>
      </defs>
      {outfit?.bg && <OutfitBackground id={outfit.bg} uid={uid} />}
      {stage >= 6 && (
        <g>
          <circle cx="60" cy="62" r="57" fill={`url(#${auraId})`} />
          <path d="M14 24 l3 6 6 1 -5 4 1 6 -5-3 -5 3 1-6 -5-4 6-1z" fill="#facc15" />
          <path d="M102 16 l2 4 4 1 -3 3 1 4 -4-2 -4 2 1-4 -3-3 4-1z" fill="#facc15" />
          <path d="M104 80 l2 4 4 1 -3 3 1 4 -4-2 -4 2 1-4 -3-3 4-1z" fill="#facc15" />
        </g>
      )}
      <ellipse cx="60" cy="114" rx="28" ry="4.5" fill="#0f172a" opacity="0.12" />
      <g transform={`translate(60 72) scale(${scale}) translate(-60 -72)`}>
        {stage >= 4 && (
          <path
            d="M30 78 Q18 112 34 114 L86 114 Q102 112 90 78 Q60 96 30 78 Z"
            fill="#6366f1"
            stroke="#3730a3"
            strokeWidth="1.5"
          />
        )}
        {kind === 'fox' && (
          <g stroke={l.line} strokeWidth="1.5" strokeLinejoin="round">
            <path d="M82 104 Q110 106 108 80 Q100 92 84 94 Z" fill={l.body} />
            <path d="M104 86 Q109 82 108 80 Q102 84 100 92 Z" fill="#fff7ed" />
          </g>
        )}
        {kind === 'pixel' && (
          <g fill="#4ade80" stroke="#166534" strokeWidth="1.5" strokeLinejoin="round">
            <path d="M84 100 Q104 102 106 88 Q98 94 88 92 Z" />
            <path d="M30 84 L16 74 L22 90 Z" fill="#a7f3d0" />
            <path d="M90 84 L104 74 L98 90 Z" fill="#a7f3d0" />
          </g>
        )}
        {/* Thân nhỏ */}
        {kind === 'bit' ? (
          <rect x="38" y="80" width="44" height="32" rx="12" fill={l.body} stroke={l.line} strokeWidth="2" />
        ) : (
          <ellipse cx="60" cy="96" rx="26" ry="18" fill={l.body} stroke={l.line} strokeWidth="2" />
        )}
        <ellipse cx="60" cy="99" rx="15" ry="11" fill={l.belly} />
        {kind === 'bit' && <circle cx="60" cy="97" r="4" fill="#f472b6" />}
        <Arms kind={kind} l={l} />
        <g fill={kind === 'panda' ? '#1f2937' : kind === 'capy' ? '#9a6a40' : l.body} stroke={l.line} strokeWidth="1.5">
          <ellipse cx="48" cy="112" rx="8" ry="4.5" />
          <ellipse cx="72" cy="112" rx="8" ry="4.5" />
        </g>
        <BackTop kind={kind} l={l} />
        {/* Đầu to */}
        {kind === 'bit' ? (
          <rect x="24" y="28" width="72" height="58" rx="24" fill={l.head} stroke={l.line} strokeWidth="2.5" />
        ) : (
          <ellipse
            cx={HEAD.cx}
            cy={HEAD.cy}
            rx={kind === 'capy' ? 37 : HEAD.rx}
            ry={kind === 'capy' ? 28 : HEAD.ry}
            fill={l.head}
            stroke={l.line}
            strokeWidth="2.5"
          />
        )}
        <Eyes kind={kind} l={l} />
        <Mouth kind={kind} l={l} />
        {kind !== 'bit' && (
          <g fill="#fb7185" opacity="0.5">
            <ellipse cx="36" cy="67" rx="5.5" ry="3.5" />
            <ellipse cx="84" cy="67" rx="5.5" ry="3.5" />
          </g>
        )}
        <FrontTop kind={kind} />
        {outfit?.glasses && <OutfitGlasses id={outfit.glasses} />}
        <Accessories stage={stage} hideHead={Boolean(outfit?.hat)} hideNeck={Boolean(outfit?.neck)} />
        {outfit?.neck && <OutfitNeck id={outfit.neck} />}
        {outfit?.hat && <OutfitHat id={outfit.hat} topY={kind === 'bit' ? 28 : HEAD.cy - (kind === 'capy' ? 28 : HEAD.ry)} />}
      </g>
    </svg>
  );
}
