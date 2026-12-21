import { createElement, type CSSProperties, type ReactNode } from 'react';
import { cn } from '@/lib/utils';

/**
 * Khung "kết quả hiển thị trên trình duyệt" cho câu hỏi HTML
 * (vd: "Đoạn lệnh HTML nào sau đây hiển thị kết quả sau trên trình duyệt?").
 *
 * Đề bài ghi kết quả trong khối ```ket-qua ... ``` (mã HTML). Mã này KHÔNG được
 * chèn thẳng vào trang: DOMParser chỉ phân tích (không chạy script, không tải ảnh),
 * sau đó từng nút được dựng lại bằng React theo danh sách thẻ/thuộc tính cho phép.
 * Thẻ lạ bị bỏ vỏ (giữ chữ bên trong); script/style/iframe... bị bỏ hẳn.
 */

const DROP_TAGS = new Set([
  'script', 'style', 'iframe', 'object', 'embed', 'link', 'meta', 'title', 'head',
  'noscript', 'template', 'svg', 'math', 'video', 'audio', 'canvas',
]);

const TAG_CLASS: Record<string, string> = {
  b: 'font-bold',
  strong: 'font-bold',
  i: 'italic',
  em: 'italic',
  cite: 'italic',
  u: 'underline',
  ins: 'underline',
  s: 'line-through',
  del: 'line-through',
  strike: 'line-through',
  mark: 'bg-yellow-200 text-inherit',
  small: 'text-[0.83em]',
  sub: 'align-sub text-[0.75em]',
  sup: 'align-super text-[0.75em]',
  code: 'font-mono',
  pre: 'my-3 font-mono whitespace-pre',
  h1: 'my-3 text-[2em] font-bold leading-tight',
  h2: 'my-3 text-[1.5em] font-bold leading-tight',
  h3: 'my-3 text-[1.17em] font-bold',
  h4: 'my-3 font-bold',
  h5: 'my-3 text-[0.83em] font-bold',
  h6: 'my-3 text-[0.67em] font-bold',
  p: 'my-3',
  div: '',
  span: '',
  label: '',
  blockquote: 'my-3 ml-10',
  ul: 'my-3 list-disc pl-10',
  ol: 'my-3 list-decimal pl-10',
  li: '',
  table: 'my-1 border-separate [border-spacing:2px]',
  caption: 'text-center',
  thead: '',
  tbody: '',
  tfoot: '',
  tr: '',
  th: 'px-1 py-0.5 text-center font-bold',
  td: 'px-1 py-0.5',
  hr: 'my-2 border-t border-slate-400',
  br: '',
  form: '',
};

/** Thuộc tính CSS nội tuyến được phép (để thể hiện màu, căn lề, kiểu chữ). */
const STYLE_PROPS: Record<string, keyof CSSProperties> = {
  'text-align': 'textAlign',
  color: 'color',
  'background-color': 'backgroundColor',
  background: 'backgroundColor',
  'font-weight': 'fontWeight',
  'font-style': 'fontStyle',
  'font-size': 'fontSize',
  'text-decoration': 'textDecoration',
  'list-style-type': 'listStyleType',
};

const SAFE_STYLE_VALUE = /^[#(),.%\w\s-]{1,40}$/;

function parseInlineStyle(raw: string | null): CSSProperties | undefined {
  if (!raw) return undefined;
  const style: Record<string, string> = {};
  for (const decl of raw.split(';')) {
    const [prop, ...rest] = decl.split(':');
    const key = STYLE_PROPS[prop?.trim().toLowerCase() ?? ''];
    const value = rest.join(':').trim();
    if (key && value && SAFE_STYLE_VALUE.test(value) && !/url|expression/i.test(value)) {
      style[key] = value;
    }
  }
  return Object.keys(style).length > 0 ? (style as CSSProperties) : undefined;
}

function intAttr(el: Element, name: string): number | undefined {
  const value = Number.parseInt(el.getAttribute(name) ?? '', 10);
  return Number.isFinite(value) && value > 0 && value < 100 ? value : undefined;
}

const LIST_TYPES: Record<string, string> = {
  '1': 'decimal',
  a: 'lower-alpha',
  A: 'upper-alpha',
  i: 'lower-roman',
  I: 'upper-roman',
  disc: 'disc',
  circle: 'circle',
  square: 'square',
};

function renderInput(el: Element, key: number): ReactNode {
  const type = (el.getAttribute('type') ?? 'text').toLowerCase();
  if (type === 'checkbox' || type === 'radio') {
    return (
      <input
        key={key}
        type={type}
        disabled
        defaultChecked={el.hasAttribute('checked')}
        className="mx-1 align-middle accent-slate-600"
      />
    );
  }
  if (type === 'submit' || type === 'button' || type === 'reset') {
    return (
      <span key={key} className="mx-1 inline-block rounded border border-slate-400 bg-slate-100 px-2 py-0.5 text-sm">
        {el.getAttribute('value') ?? (type === 'reset' ? 'Reset' : 'Submit')}
      </span>
    );
  }
  const value = el.getAttribute('value') ?? '';
  return (
    <input
      key={key}
      type={type === 'password' ? 'password' : 'text'}
      readOnly
      tabIndex={-1}
      // Ô mật khẩu luôn hiện dấu chấm tròn như trình duyệt khi người dùng đã gõ.
      defaultValue={type === 'password' && !value ? 'matkhau' : value}
      placeholder={el.getAttribute('placeholder') ?? undefined}
      size={intAttr(el, 'size') ?? 20}
      className="mx-1 rounded-sm border border-slate-500 bg-white px-1 py-0.5 align-middle text-sm"
    />
  );
}

function renderNode(node: Node, key: number, tableBorder: boolean): ReactNode {
  if (node.nodeType === Node.TEXT_NODE) return node.textContent;
  if (node.nodeType !== Node.ELEMENT_NODE) return null;

  const el = node as Element;
  const tag = el.tagName.toLowerCase();
  if (DROP_TAGS.has(tag)) return null;

  const border = tag === 'table' ? el.hasAttribute('border') && el.getAttribute('border') !== '0' : tableBorder;
  const children = Array.from(el.childNodes).map((child, i) => renderNode(child, i, border));

  if (tag === 'input') return renderInput(el, key);
  if (tag === 'img') {
    return (
      <span key={key} className="mx-1 inline-flex items-center rounded border border-dashed border-slate-400 px-2 py-1 text-xs text-slate-500">
        🖼 {el.getAttribute('alt') || 'hình ảnh'}
      </span>
    );
  }
  if (tag === 'a') {
    return (
      <span key={key} className="cursor-default text-blue-700 underline">
        {children}
      </span>
    );
  }
  if (tag === 'button') {
    return (
      <span key={key} className="mx-1 inline-block rounded border border-slate-400 bg-slate-100 px-2 py-0.5 text-sm">
        {children}
      </span>
    );
  }
  if (tag === 'html' || tag === 'body' || !(tag in TAG_CLASS)) {
    // Thẻ không hỗ trợ: giữ phần chữ bên trong như trình duyệt bỏ qua thẻ lạ.
    return children.length > 0 ? <span key={key}>{children}</span> : null;
  }

  const props: Record<string, unknown> = {
    key,
    className: cn(TAG_CLASS[tag], (tag === 'td' || tag === 'th') && border && 'border border-slate-500 min-w-12 h-7'),
    style: parseInlineStyle(el.getAttribute('style')),
  };
  if (tag === 'table' && border) props.className = cn(props.className as string, 'border border-slate-500');
  if (tag === 'td' || tag === 'th') {
    props.rowSpan = intAttr(el, 'rowspan');
    props.colSpan = intAttr(el, 'colspan');
    const align = el.getAttribute('align');
    if (align && /^(left|right|center)$/i.test(align)) {
      props.style = { ...(props.style as CSSProperties | undefined), textAlign: align.toLowerCase() as CSSProperties['textAlign'] };
    }
  }
  if (tag === 'ol') props.start = intAttr(el, 'start');
  if (tag === 'ol' || tag === 'ul') {
    const listType = LIST_TYPES[el.getAttribute('type') ?? ''];
    if (listType) props.style = { ...(props.style as CSSProperties | undefined), listStyleType: listType };
  }
  if (tag === 'br' || tag === 'hr') return createElement(tag, props);
  return createElement(tag, props, ...children);
}

function renderSafeHtml(html: string): ReactNode {
  if (typeof DOMParser === 'undefined') return html;
  const doc = new DOMParser().parseFromString(html, 'text/html');
  return Array.from(doc.body.childNodes).map((child, i) => renderNode(child, i, false));
}

export function HtmlResultPreview({ html }: { html: string }) {
  return (
    <figure className="my-3 overflow-hidden rounded-xl border border-slate-300 bg-white shadow-xs">
      <figcaption className="flex items-center gap-1.5 border-b border-slate-200 bg-slate-100 px-3 py-1.5 text-xs font-medium text-slate-500">
        <span className="h-2.5 w-2.5 rounded-full bg-rose-400" />
        <span className="h-2.5 w-2.5 rounded-full bg-amber-400" />
        <span className="h-2.5 w-2.5 rounded-full bg-emerald-400" />
        <span className="ml-2">Kết quả hiển thị trên trình duyệt</span>
      </figcaption>
      <div className="overflow-x-auto px-4 py-3 font-serif text-base leading-normal text-black [&>*:first-child]:mt-0 [&>*:last-child]:mb-0">
        {renderSafeHtml(html)}
      </div>
    </figure>
  );
}
