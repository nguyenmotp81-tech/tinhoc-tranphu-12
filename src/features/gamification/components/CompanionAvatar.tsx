import { useId } from 'react';
import { cn } from '@/lib/utils';
import { COMPANION_STAGES, COMPANIONS } from '../companions';
import type { CompanionKind } from '../services/gamificationService';

interface Palette {
  body: string;
  belly: string;
  accent: string;
  dark: string;
}

const PALETTES: Record<CompanionKind, Palette> = {
  bit: { body: '#60a5fa', belly: '#dbeafe', accent: '#2563eb', dark: '#1e3a8a' },
  byte: { body: '#d97706', belly: '#fef3c7', accent: '#92400e', dark: '#451a03' },
  pixel: { body: '#34d399', belly: '#d1fae5', accent: '#059669', dark: '#064e3b' },
  code: { body: '#a78bfa', belly: '#ede9fe', accent: '#7c3aed', dark: '#3b0764' },
};

function Ears({ kind, p }: { kind: CompanionKind; p: Palette }) {
  switch (kind) {
    case 'bit':
      return (
        <g>
          <line x1="60" y1="30" x2="60" y2="18" stroke={p.dark} strokeWidth="3" strokeLinecap="round" />
          <circle cx="60" cy="15" r="5" fill="#facc15" stroke={p.dark} strokeWidth="2" />
          <rect x="24" y="52" width="8" height="18" rx="3" fill={p.accent} />
          <rect x="88" y="52" width="8" height="18" rx="3" fill={p.accent} />
        </g>
      );
    case 'byte':
      return (
        <g fill={p.accent}>
          <path d="M34 40 L30 20 L48 33 Z" />
          <path d="M86 40 L90 20 L72 33 Z" />
        </g>
      );
    case 'pixel':
      return (
        <g fill="#fbbf24" stroke={p.dark} strokeWidth="1.5">
          <path d="M40 34 L36 18 L48 30 Z" />
          <path d="M80 34 L84 18 L72 30 Z" />
          <path d="M60 28 L56 18 L64 18 Z" fill={p.accent} />
        </g>
      );
    case 'code':
      return (
        <g fill={p.body} stroke={p.dark} strokeWidth="2" strokeLinejoin="round">
          <path d="M34 42 L32 18 L52 32 Z" />
          <path d="M86 42 L88 18 L68 32 Z" />
          <path d="M37 36 L36 25 L45 31 Z" fill="#fbcfe8" stroke="none" />
          <path d="M83 36 L84 25 L75 31 Z" fill="#fbcfe8" stroke="none" />
        </g>
      );
  }
}

function Face({ kind, p }: { kind: CompanionKind; p: Palette }) {
  const eyeY = kind === 'byte' ? 54 : 56;
  return (
    <g>
      {kind === 'byte' && (
        <g fill="#fff" stroke={p.accent} strokeWidth="3">
          <circle cx="47" cy={eyeY} r="11" />
          <circle cx="73" cy={eyeY} r="11" />
        </g>
      )}
      {kind === 'bit' ? (
        <g>
          <rect x="38" y="46" width="44" height="22" rx="8" fill={p.dark} />
          <rect x="45" y="52" width="9" height="9" rx="2" fill="#67e8f9" />
          <rect x="66" y="52" width="9" height="9" rx="2" fill="#67e8f9" />
        </g>
      ) : (
        <g fill={p.dark}>
          <circle cx="47" cy={eyeY} r="5" />
          <circle cx="73" cy={eyeY} r="5" />
          <circle cx="49" cy={eyeY - 2} r="1.6" fill="#fff" />
          <circle cx="75" cy={eyeY - 2} r="1.6" fill="#fff" />
        </g>
      )}
      {kind === 'byte' ? (
        <path d="M56 64 L64 64 L60 71 Z" fill="#f59e0b" stroke={p.dark} strokeWidth="1.5" />
      ) : kind === 'code' ? (
        <g stroke={p.dark} strokeWidth="2" fill="none" strokeLinecap="round">
          <path d="M55 68 Q60 72 65 68" />
          <line x1="30" y1="64" x2="42" y2="66" />
          <line x1="30" y1="70" x2="42" y2="69" />
          <line x1="90" y1="64" x2="78" y2="66" />
          <line x1="90" y1="70" x2="78" y2="69" />
        </g>
      ) : kind === 'pixel' ? (
        <path d="M52 68 Q60 75 68 68" stroke={p.dark} strokeWidth="2.5" fill="none" strokeLinecap="round" />
      ) : (
        <rect x="52" y="72" width="16" height="3" rx="1.5" fill={p.dark} />
      )}
      <circle cx="40" cy="68" r="4" fill="#fb7185" opacity="0.45" />
      <circle cx="80" cy="68" r="4" fill="#fb7185" opacity="0.45" />
    </g>
  );
}

function Accessories({ stage, p }: { stage: number; p: Palette }) {
  return (
    <g>
      {/* Cấp 2: khăn quàng */}
      {stage >= 2 && (
        <path d="M38 80 Q60 90 82 80 L80 87 Q60 96 40 87 Z" fill="#ef4444" stroke="#991b1b" strokeWidth="1.5" />
      )}
      {/* Cấp 3: băng đô chiến binh */}
      {stage >= 3 && stage < 5 && (
        <g>
          <rect x="34" y="36" width="52" height="7" rx="3" fill={p.accent} />
          <path d="M86 39 L97 34 L95 44 Z" fill={p.accent} />
        </g>
      )}
      {/* Cấp 5: vương miện */}
      {stage >= 5 && (
        <path
          d="M40 34 L44 18 L52 28 L60 14 L68 28 L76 18 L80 34 Z"
          fill="#facc15"
          stroke="#a16207"
          strokeWidth="1.5"
          strokeLinejoin="round"
        />
      )}
      {stage >= 5 && <circle cx="60" cy="22" r="2.5" fill="#ef4444" />}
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
}

export function CompanionAvatar({ kind, level, size = 96, className, animated = false }: CompanionAvatarProps) {
  const auraId = `aura-${useId().replace(/:/g, '')}`;
  const p = PALETTES[kind];
  const stage = Math.min(6, Math.max(1, Math.round(level)));
  const scale = 0.82 + stage * 0.03;

  return (
    <svg
      viewBox="0 0 120 120"
      width={size}
      height={size}
      className={cn(animated && 'companion-bob', className)}
      role="img"
      aria-label={`${COMPANIONS[kind].species} ${COMPANIONS[kind].name} — ${COMPANION_STAGES[stage - 1]}`}
    >
      {/* Cấp 6: hào quang vàng + sao */}
      {stage >= 6 && (
        <g>
          <circle cx="60" cy="62" r="56" fill={`url(#${auraId})`} />
          <path d="M14 24 l3 6 6 1 -5 4 1 6 -5-3 -5 3 1-6 -5-4 6-1z" fill="#facc15" />
          <path d="M100 18 l2 4 4 1 -3 3 1 4 -4-2 -4 2 1-4 -3-3 4-1z" fill="#facc15" />
        </g>
      )}
      <defs>
        <radialGradient id={auraId}>
          <stop offset="55%" stopColor="#fde68a" stopOpacity="0.9" />
          <stop offset="100%" stopColor="#fde68a" stopOpacity="0" />
        </radialGradient>
      </defs>
      <ellipse cx="60" cy="112" rx="30" ry="5" fill="#0f172a" opacity="0.12" />
      <g transform={`translate(60 70) scale(${scale}) translate(-60 -70)`}>
        {/* Cấp 4: áo choàng (vẽ sau lưng) */}
        {stage >= 4 && (
          <path d="M26 70 Q14 110 32 114 L88 114 Q106 110 94 70 Q60 92 26 70 Z" fill="#6366f1" stroke="#3730a3" strokeWidth="1.5" />
        )}
        <Ears kind={kind} p={p} />
        {/* Thân */}
        {kind === 'bit' ? (
          <rect x="30" y="30" width="60" height="78" rx="20" fill={p.body} stroke={p.dark} strokeWidth="2.5" />
        ) : (
          <ellipse cx="60" cy="70" rx="32" ry="38" fill={p.body} stroke={p.dark} strokeWidth="2.5" />
        )}
        <ellipse cx="60" cy="88" rx="18" ry="16" fill={p.belly} />
        {kind === 'pixel' && (
          <g fill={p.accent}>
            <path d="M88 84 Q104 80 102 66 Q96 76 88 76 Z" />
          </g>
        )}
        {kind === 'bit' && <circle cx="60" cy="88" r="5" fill={p.accent} />}
        <Face kind={kind} p={p} />
        <Accessories stage={stage} p={p} />
      </g>
    </svg>
  );
}
