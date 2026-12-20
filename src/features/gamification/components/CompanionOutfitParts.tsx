/*
 * Các món đồ trong tủ đồ nhân vật đồng hành, vẽ trong hệ tọa độ 120×120 của CompanionAvatar.
 * Đầu nhân vật: tâm (60, 56); mắt ở (45, 56) và (75, 56); cổ quanh y ≈ 84–90.
 */

function Star({ x, y, r, fill }: { x: number; y: number; r: number; fill: string }) {
  const pts = Array.from({ length: 10 }, (_, i) => {
    const a = (Math.PI / 5) * i - Math.PI / 2;
    const rr = i % 2 === 0 ? r : r * 0.45;
    return `${(x + rr * Math.cos(a)).toFixed(1)},${(y + rr * Math.sin(a)).toFixed(1)}`;
  }).join(' ');
  return <polygon points={pts} fill={fill} />;
}

function Heart({ x, y, s, fill }: { x: number; y: number; s: number; fill: string }) {
  return (
    <path
      transform={`translate(${x} ${y}) scale(${s})`}
      d="M0 3 C-2 -1 -8 -1 -8 4 C-8 8 -3 11 0 14 C3 11 8 8 8 4 C8 -1 2 -1 0 3 Z"
      fill={fill}
    />
  );
}

export function OutfitBackground({ id, uid }: { id: string; uid: string }) {
  const clip = `bgclip-${uid}`;
  const grad = `bggrad-${uid}`;
  let fillA = '#fdf2f8';
  let fillB = '#fce7f3';
  let decor: React.ReactNode = null;
  switch (id) {
    case 'bg_hearts':
      decor = (
        <g>
          <Heart x={20} y={22} s={0.9} fill="#f9a8d4" />
          <Heart x={98} y={30} s={0.7} fill="#f472b6" />
          <Heart x={16} y={84} s={0.6} fill="#fbcfe8" />
          <Heart x={102} y={86} s={0.8} fill="#f9a8d4" />
        </g>
      );
      break;
    case 'bg_bubbles':
      fillA = '#e0f2fe';
      fillB = '#bae6fd';
      decor = (
        <g fill="#ffffff" stroke="#7dd3fc" strokeWidth="1.2" opacity="0.9">
          <circle cx="18" cy="30" r="7" />
          <circle cx="28" cy="16" r="4" />
          <circle cx="100" cy="24" r="6" />
          <circle cx="104" cy="82" r="8" />
          <circle cx="14" cy="80" r="5" />
        </g>
      );
      break;
    case 'bg_clouds':
      fillA = '#dbeafe';
      fillB = '#bfdbfe';
      decor = (
        <g fill="#ffffff">
          <ellipse cx="22" cy="28" rx="14" ry="7" />
          <ellipse cx="30" cy="23" rx="8" ry="6" />
          <ellipse cx="98" cy="40" rx="13" ry="6" />
          <ellipse cx="104" cy="35" rx="7" ry="5" />
        </g>
      );
      break;
    case 'bg_stars':
      fillA = '#fef9c3';
      fillB = '#fde68a';
      decor = (
        <g>
          <Star x={18} y={24} r={7} fill="#facc15" />
          <Star x={102} y={22} r={6} fill="#fb923c" />
          <Star x={14} y={84} r={5} fill="#f59e0b" />
          <Star x={106} y={80} r={7} fill="#facc15" />
        </g>
      );
      break;
    case 'bg_rainbow':
      fillA = '#f0f9ff';
      fillB = '#e0f2fe';
      decor = (
        <g fill="none" strokeWidth="5" opacity="0.85">
          <path d="M6 96 A54 54 0 0 1 114 96" stroke="#fca5a5" />
          <path d="M12 96 A48 48 0 0 1 108 96" stroke="#fde68a" />
          <path d="M18 96 A42 42 0 0 1 102 96" stroke="#86efac" />
          <path d="M24 96 A36 36 0 0 1 96 96" stroke="#93c5fd" />
        </g>
      );
      break;
    case 'bg_confetti':
      fillA = '#fff7ed';
      fillB = '#ffedd5';
      decor = (
        <g>
          <rect x="14" y="20" width="6" height="3" fill="#f472b6" transform="rotate(30 17 21)" />
          <rect x="96" y="18" width="6" height="3" fill="#60a5fa" transform="rotate(-20 99 19)" />
          <rect x="20" y="70" width="6" height="3" fill="#34d399" transform="rotate(60 23 71)" />
          <rect x="100" y="66" width="6" height="3" fill="#facc15" transform="rotate(15 103 67)" />
          <circle cx="30" cy="38" r="2.5" fill="#a78bfa" />
          <circle cx="92" cy="44" r="2.5" fill="#fb7185" />
          <circle cx="12" cy="52" r="2" fill="#facc15" />
          <circle cx="108" cy="54" r="2" fill="#34d399" />
        </g>
      );
      break;
    case 'bg_galaxy':
      fillA = '#4c1d95';
      fillB = '#1e1b4b';
      decor = (
        <g>
          <Star x={18} y={24} r={4} fill="#fef08a" />
          <Star x={102} y={20} r={3} fill="#ffffff" />
          <Star x={14} y={82} r={3} fill="#f0abfc" />
          <Star x={104} y={78} r={4} fill="#fef08a" />
          <circle cx="30" cy="48" r="1.3" fill="#fff" />
          <circle cx="94" cy="50" r="1.3" fill="#fff" />
          <circle cx="86" cy="12" r="1" fill="#fff" />
        </g>
      );
      break;
    default:
      return null;
  }
  return (
    <g>
      <defs>
        <clipPath id={clip}>
          <circle cx="60" cy="60" r="58" />
        </clipPath>
        <radialGradient id={grad} cx="50%" cy="40%" r="70%">
          <stop offset="0%" stopColor={fillA} />
          <stop offset="100%" stopColor={fillB} />
        </radialGradient>
      </defs>
      <g clipPath={`url(#${clip})`}>
        <circle cx="60" cy="60" r="58" fill={`url(#${grad})`} />
        {decor}
      </g>
    </g>
  );
}

export function OutfitGlasses({ id }: { id: string }) {
  switch (id) {
    case 'glasses_round':
      return (
        <g fill="#ffffff" fillOpacity="0.25" stroke="#1f2937" strokeWidth="2.2">
          <circle cx="45" cy="56" r="10" />
          <circle cx="75" cy="56" r="10" />
          <path d="M55 56 Q60 52 65 56" fill="none" />
        </g>
      );
    case 'glasses_heart':
      return (
        <g stroke="#be185d" strokeWidth="1.6">
          <Heart x={45} y={50} s={1.25} fill="#f472b6" />
          <Heart x={75} y={50} s={1.25} fill="#f472b6" />
          <path d="M55 57 L65 57" />
          <circle cx="41" cy="53" r="1.6" fill="#fff" stroke="none" />
          <circle cx="71" cy="53" r="1.6" fill="#fff" stroke="none" />
        </g>
      );
    case 'glasses_star':
      return (
        <g>
          <Star x={45} y={57} r={12} fill="#facc15" />
          <Star x={75} y={57} r={12} fill="#facc15" />
          <Star x={45} y={57} r={7} fill="#fef9c3" />
          <Star x={75} y={57} r={7} fill="#fef9c3" />
          <path d="M55 56 L65 56" stroke="#ca8a04" strokeWidth="2" />
        </g>
      );
    case 'glasses_cool':
      return (
        <g>
          <path d="M32 50 L58 50 L56 62 Q45 66 34 62 Z" fill="#111827" />
          <path d="M62 50 L88 50 L86 62 Q75 66 64 62 Z" fill="#111827" />
          <path d="M58 52 L62 52" stroke="#111827" strokeWidth="2.5" />
          <path d="M36 53 L42 53" stroke="#60a5fa" strokeWidth="2" strokeLinecap="round" />
          <path d="M66 53 L72 53" stroke="#60a5fa" strokeWidth="2" strokeLinecap="round" />
        </g>
      );
    case 'glasses_pixel':
      return (
        <g fill="#111827">
          <rect x="30" y="50" width="60" height="4" />
          <rect x="34" y="54" width="20" height="4" />
          <rect x="66" y="54" width="20" height="4" />
          <rect x="38" y="58" width="12" height="4" />
          <rect x="70" y="58" width="12" height="4" />
          <rect x="34" y="54" width="4" height="4" fill="#ffffff" />
          <rect x="66" y="54" width="4" height="4" fill="#ffffff" />
        </g>
      );
    default:
      return null;
  }
}

export function OutfitNeck({ id }: { id: string }) {
  switch (id) {
    case 'neck_bow':
      return (
        <g stroke="#be185d" strokeWidth="1.5" strokeLinejoin="round">
          <path d="M60 86 L46 79 L46 93 Z" fill="#f472b6" />
          <path d="M60 86 L74 79 L74 93 Z" fill="#f472b6" />
          <circle cx="60" cy="86" r="4" fill="#ec4899" />
        </g>
      );
    case 'neck_bell':
      return (
        <g>
          <path d="M38 83 Q60 91 82 83" stroke="#dc2626" strokeWidth="4" fill="none" strokeLinecap="round" />
          <circle cx="60" cy="92" r="6" fill="#facc15" stroke="#a16207" strokeWidth="1.5" />
          <path d="M56 93 L64 93" stroke="#a16207" strokeWidth="1.2" />
          <circle cx="60" cy="95.5" r="1.2" fill="#a16207" />
        </g>
      );
    case 'neck_scarf':
      return (
        <g stroke="#1d4ed8" strokeWidth="1.2">
          <path d="M36 82 Q60 92 84 82 L83 90 Q60 100 37 90 Z" fill="#60a5fa" />
          <path d="M44 86 L44 93 M52 88 L52 95 M60 89 L60 96 M68 88 L68 95 M76 86 L76 93" stroke="#ffffff" strokeWidth="2" />
          <path d="M72 90 L78 106 L69 104 Z" fill="#60a5fa" />
        </g>
      );
    case 'neck_tie':
      return (
        <g>
          <path d="M48 82 L60 88 L72 82 L70 88 L60 92 L50 88 Z" fill="#ffffff" stroke="#94a3b8" strokeWidth="1" />
          <path d="M57 88 L63 88 L62 92 L65 106 L60 110 L55 106 L58 92 Z" fill="#dc2626" stroke="#991b1b" strokeWidth="1.2" />
        </g>
      );
    case 'neck_medal':
      return (
        <g>
          <path d="M46 80 L56 98 M74 80 L64 98" stroke="#2563eb" strokeWidth="4" strokeLinecap="round" />
          <circle cx="60" cy="101" r="8" fill="#facc15" stroke="#a16207" strokeWidth="1.5" />
          <Star x={60} y={101} r={4.5} fill="#fef9c3" />
        </g>
      );
    default:
      return null;
  }
}

/** Mũ đội trên đỉnh đầu: topY là tọa độ y của đỉnh đầu nhân vật. */
export function OutfitHat({ id, topY }: { id: string; topY: number }) {
  const t = topY;
  switch (id) {
    case 'hat_flower':
      return (
        <g>
          <path d={`M30 ${t + 14} Q60 ${t - 2} 90 ${t + 14}`} stroke="#16a34a" strokeWidth="3" fill="none" />
          {[34, 46, 60, 74, 86].map((x, i) => (
            <g key={x}>
              <circle cx={x} cy={t + (i === 2 ? 5 : i % 4 === 0 ? 12 : 7)} r="5.5" fill={['#f472b6', '#fde047', '#f9a8d4', '#fde047', '#f472b6'][i]} />
              <circle cx={x} cy={t + (i === 2 ? 5 : i % 4 === 0 ? 12 : 7)} r="2" fill="#fb923c" />
            </g>
          ))}
        </g>
      );
    case 'hat_cap':
      return (
        <g stroke="#1e40af" strokeWidth="1.5" strokeLinejoin="round">
          <path d={`M34 ${t + 14} Q36 ${t - 10} 60 ${t - 10} Q84 ${t - 10} 86 ${t + 14} Z`} fill="#3b82f6" />
          <path d={`M60 ${t + 12} Q86 ${t + 8} 100 ${t + 16} Q84 ${t + 20} 60 ${t + 16} Z`} fill="#1d4ed8" />
          <circle cx="60" cy={t - 9} r="2.5" fill="#1d4ed8" />
          <circle cx="50" cy={t + 2} r="4" fill="#fde047" stroke="none" />
        </g>
      );
    case 'hat_bow':
      return (
        <g stroke="#be185d" strokeWidth="1.5" strokeLinejoin="round" transform={`translate(70 ${t + 2}) rotate(15)`}>
          <path d="M0 0 L-14 -9 L-14 9 Z" fill="#f472b6" />
          <path d="M0 0 L14 -9 L14 9 Z" fill="#f472b6" />
          <circle cx="0" cy="0" r="4" fill="#ec4899" />
        </g>
      );
    case 'hat_beanie':
      return (
        <g stroke="#7c2d12" strokeWidth="1.2">
          <path d={`M30 ${t + 14} Q30 ${t - 16} 60 ${t - 16} Q90 ${t - 16} 90 ${t + 14} Z`} fill="#fb923c" />
          <path d={`M30 ${t + 8} L90 ${t + 8} L90 ${t + 16} L30 ${t + 16} Z`} fill="#fed7aa" />
          <path d={`M36 ${t - 2} L84 ${t - 2}`} stroke="#fff7ed" strokeWidth="3" />
          <circle cx="60" cy={t - 19} r="7" fill="#fff7ed" />
        </g>
      );
    case 'hat_party':
      return (
        <g transform={`rotate(-12 60 ${t})`}>
          <path d={`M46 ${t + 6} L60 ${t - 30} L74 ${t + 6} Z`} fill="#a78bfa" stroke="#6d28d9" strokeWidth="1.5" strokeLinejoin="round" />
          <path d={`M50 ${t - 4} L70 ${t - 4} M54 ${t - 14} L66 ${t - 14}`} stroke="#fde047" strokeWidth="3" />
          <circle cx="60" cy={t - 31} r="5" fill="#f472b6" />
        </g>
      );
    case 'hat_grad':
      return (
        <g>
          <path d={`M40 ${t + 4} L40 ${t - 6} Q60 ${t - 1} 80 ${t - 6} L80 ${t + 4} Q60 ${t + 9} 40 ${t + 4} Z`} fill="#1f2937" />
          <path d={`M24 ${t - 8} L60 ${t - 20} L96 ${t - 8} L60 ${t + 4} Z`} fill="#111827" stroke="#374151" strokeWidth="1" />
          <path d={`M60 ${t - 8} L86 ${t - 6} L88 ${t + 12}`} stroke="#facc15" strokeWidth="2" fill="none" />
          <circle cx="88" cy={t + 14} r="3" fill="#facc15" />
        </g>
      );
    case 'hat_witch':
      return (
        <g stroke="#4c1d95" strokeWidth="1.5" strokeLinejoin="round">
          <ellipse cx="60" cy={t + 6} rx="38" ry="7" fill="#6d28d9" />
          <path d={`M42 ${t + 5} Q50 ${t - 22} 64 ${t - 38} Q66 ${t - 24} 78 ${t + 5} Z`} fill="#7c3aed" />
          <path d={`M44 ${t - 1} Q60 ${t + 3} 77 ${t - 1}`} stroke="#facc15" strokeWidth="4" fill="none" />
          <Star x={58} y={t - 14} r={4} fill="#fde047" />
        </g>
      );
    case 'hat_tiara':
      return (
        <g>
          <path
            d={`M40 ${t + 6} L44 ${t - 10} L52 ${t} L60 ${t - 16} L68 ${t} L76 ${t - 10} L80 ${t + 6} Z`}
            fill="#fbcfe8"
            stroke="#db2777"
            strokeWidth="1.5"
            strokeLinejoin="round"
          />
          <Heart x={60} y={t - 6} s={0.7} fill="#ec4899" />
          <circle cx="44" cy={t - 10} r="2.2" fill="#a78bfa" />
          <circle cx="76" cy={t - 10} r="2.2" fill="#a78bfa" />
        </g>
      );
    default:
      return null;
  }
}
