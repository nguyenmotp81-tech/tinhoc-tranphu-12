import 'highlight.js/styles/github-dark.css';
import { Check, Copy, Maximize2, X } from 'lucide-react';
import { isValidElement, memo, useMemo, useState, type ReactNode } from 'react';
import type { Components } from 'react-markdown';
import ReactMarkdown from 'react-markdown';
import rehypeHighlight from 'rehype-highlight';
import remarkBreaks from 'remark-breaks';
import remarkGfm from 'remark-gfm';
import { HtmlResultPreview } from '@/components/common/HtmlResultPreview';
import { createHeadingIdAssigner } from '@/lib/markdown';
import { cn } from '@/lib/utils';

interface MarkdownRendererProps {
  content: string;
  className?: string;
  /**
   * Giữ xuống dòng đơn thành ngắt dòng (dùng cho câu hỏi/phương án nhập từ đề Word,
   * nơi mỗi dòng là một ý riêng: lược đồ bảng, các bước, đoạn mã chưa rào ```).
   */
  preserveLineBreaks?: boolean;
}

function extractPlainText(node: ReactNode): string {
  if (typeof node === 'string' || typeof node === 'number') return String(node);
  if (Array.isArray(node)) return node.map(extractPlainText).join('');
  if (isValidElement<{ children?: ReactNode }>(node)) {
    return extractPlainText(node.props.children);
  }
  return '';
}

function CodeBlockWrapper({
  children,
  language,
}: {
  children: ReactNode;
  language?: string;
}) {
  const [copied, setCopied] = useState(false);

  const handleCopy = () => {
    const text = extractPlainText(children).trimEnd();
    void navigator.clipboard.writeText(text);
    setCopied(true);
    window.setTimeout(() => setCopied(false), 1800);
  };

  return (
    <div className="my-4 overflow-hidden rounded-2xl border border-slate-800 bg-[#0d1117] shadow-sm">
      <div className="flex items-center justify-between border-b border-slate-800 bg-slate-900/90 px-4 py-2 text-xs text-slate-300">
        <span className="font-mono font-semibold uppercase tracking-wide text-amber-300">
          {language || 'code'}
        </span>
        <button
          type="button"
          onClick={handleCopy}
          className="inline-flex items-center gap-1 rounded-md px-2 py-1 text-xs font-medium text-slate-300 transition hover:bg-slate-800 hover:text-white cursor-pointer"
        >
          {copied ? (
            <>
              <Check className="h-3.5 w-3.5 text-emerald-400" />
              Đã sao chép
            </>
          ) : (
            <>
              <Copy className="h-3.5 w-3.5" />
              Sao chép
            </>
          )}
        </button>
      </div>
      {/* Giữ nguyên xuống dòng/thụt lề; dòng dài cuộn ngang, chương trình dài cuộn dọc */}
      <pre className="code-scroll max-h-[26rem] overflow-auto overscroll-contain whitespace-pre p-4 font-mono text-[13px] leading-relaxed text-slate-100 [tab-size:4]">
        {children}
      </pre>
    </div>
  );
}

/** Nút hast tối giản dùng để gắn id cho tiêu đề (không cần thêm thư viện kiểu). */
interface HastNode {
  type: string;
  tagName?: string;
  value?: string;
  properties?: Record<string, unknown>;
  children?: HastNode[];
}

function hastText(node: HastNode): string {
  if (node.type === 'text') return node.value ?? '';
  return (node.children ?? []).map(hastText).join('');
}

/**
 * Gắn id cố định cho tiêu đề h2/h3 ngay trên cây cú pháp, cùng quy tắc với
 * extractMarkdownToc, để Mục lục bài học nhảy đúng tới từng mục.
 */
function rehypeHeadingIds() {
  return (tree: HastNode) => {
    const nextId = createHeadingIdAssigner();
    const walk = (node: HastNode) => {
      if (node.type === 'element' && (node.tagName === 'h2' || node.tagName === 'h3')) {
        node.properties = { ...node.properties, id: nextId(hastText(node)) };
      }
      node.children?.forEach(walk);
    };
    walk(tree);
  };
}

/**
 * Khối ```ket-qua (kết quả hiển thị của câu hỏi HTML) được đổi thành một nút
 * giữ chỗ mang mã HTML dạng chữ; components.div dựng nó bằng HtmlResultPreview
 * (dựng an toàn, không chèn HTML thô). Chạy trước rehypeHighlight.
 */
function rehypeHtmlResult() {
  return (tree: HastNode) => {
    const walk = (node: HastNode) => {
      node.children = node.children?.map((child) => {
        const code = child.tagName === 'pre' ? child.children?.find((c) => c.tagName === 'code') : undefined;
        const classes = code?.properties?.className;
        if (code && Array.isArray(classes) && classes.includes('language-ket-qua')) {
          return {
            type: 'element',
            tagName: 'div',
            properties: { dataKetQua: hastText(code) },
            children: [],
          };
        }
        walk(child);
        return child;
      });
    };
    walk(tree);
  };
}

const PLUGINS_DEFAULT = [remarkGfm];
const PLUGINS_LINE_BREAKS = [remarkGfm, remarkBreaks];
const REHYPE_PLUGINS = [rehypeHeadingIds, rehypeHtmlResult, rehypeHighlight];

/**
 * memo + components cố định: trang bài học cập nhật đồng hồ thời gian học mỗi giây,
 * nếu không cố định thì toàn bộ nội dung bị dựng lại liên tục (mất vị trí cuộn, ảnh tải lại).
 */
export const MarkdownRenderer = memo(function MarkdownRenderer({
  content,
  className,
  preserveLineBreaks = false,
}: MarkdownRendererProps) {
  const [zoomedImg, setZoomedImg] = useState<{ src: string; alt: string } | null>(null);

  const components = useMemo<Components>(
    () => ({
      h1: ({ children }) => (
        <h1 className="mt-6 mb-3 text-2xl font-extrabold tracking-tight text-slate-900">
          {children}
        </h1>
      ),
      h2: ({ children, id }) => {
        return (
          <h2
            id={id}
            className="mt-8 mb-3 scroll-mt-24 border-b border-indigo-100 pb-2 text-xl font-extrabold text-slate-900"
          >
            {children}
          </h2>
        );
      },
      h3: ({ children, id }) => {
        return (
          <h3
            id={id}
            className="mt-5 mb-2 scroll-mt-24 text-base font-bold text-indigo-900"
          >
            {children}
          </h3>
        );
      },
      div: ({ node, children }) => {
        const html = node?.properties?.dataKetQua;
        if (typeof html === 'string') return <HtmlResultPreview html={html} />;
        return <div>{children}</div>;
      },
      p: ({ children }) => <p className="leading-7 text-slate-700">{children}</p>,
      ul: ({ children }) => (
        <ul className="list-disc space-y-1.5 pl-6 text-slate-700 marker:text-indigo-500">
          {children}
        </ul>
      ),
      ol: ({ children }) => (
        <ol className="list-decimal space-y-1.5 pl-6 text-slate-700 marker:font-semibold marker:text-indigo-600">
          {children}
        </ol>
      ),
      li: ({ children }) => <li className="leading-7">{children}</li>,
      strong: ({ children }) => (
        <strong className="font-bold text-slate-900">{children}</strong>
      ),
      blockquote: ({ children }) => (
        <blockquote className="my-4 rounded-r-2xl border-l-4 border-amber-400 bg-amber-50/70 px-4 py-3 text-sm text-slate-800">
          {children}
        </blockquote>
      ),
      hr: () => <hr className="my-6 border-slate-200" />,
      a: ({ href, children }) => (
        <a
          href={href}
          target="_blank"
          rel="noopener noreferrer"
          className="font-medium text-blue-600 underline decoration-blue-300 underline-offset-2 hover:text-indigo-700"
        >
          {children}
        </a>
      ),
      table: ({ children }) => (
        <div className="my-4 overflow-x-auto rounded-2xl border border-slate-200">
          <table className="w-full border-collapse text-left text-sm">{children}</table>
        </div>
      ),
      thead: ({ children }) => (
        <thead className="bg-indigo-50/80 text-xs font-bold text-indigo-950 uppercase">
          {children}
        </thead>
      ),
      tbody: ({ children }) => (
        <tbody className="divide-y divide-slate-200 bg-white">{children}</tbody>
      ),
      th: ({ children }) => <th className="px-4 py-2.5">{children}</th>,
      td: ({ children }) => <td className="px-4 py-2.5 align-top">{children}</td>,
      pre: ({ children }) => {
        let language: string | undefined;
        if (isValidElement<{ className?: string }>(children)) {
          const match = /language-([\w-]+)/.exec(children.props.className ?? '');
          language = match?.[1];
        }
        return <CodeBlockWrapper language={language}>{children}</CodeBlockWrapper>;
      },
      code: ({ className: codeClass, children, ...props }) => {
        const isBlock = Boolean(codeClass && codeClass.includes('language-'));
        if (isBlock) {
          return (
            <code className={cn('font-mono', codeClass)} {...props}>
              {children}
            </code>
          );
        }
        return (
          <code
            className="rounded-md bg-indigo-50 px-1.5 py-0.5 font-mono text-[13px] font-medium text-indigo-800"
            {...props}
          >
            {children}
          </code>
        );
      },
      img: ({ src, alt }) => {
        if (!src) return null;
        return (
          <figure className="my-5">
            <div className="group relative inline-block overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-xs">
              <img
                src={src}
                alt={alt ?? 'Hình minh họa bài học'}
                loading="lazy"
                className="max-h-96 w-auto cursor-zoom-in object-contain"
                onClick={() => setZoomedImg({ src, alt: alt ?? 'Hình minh họa' })}
              />
              <button
                type="button"
                onClick={() => setZoomedImg({ src, alt: alt ?? 'Hình minh họa' })}
                className="absolute right-2.5 bottom-2.5 rounded-lg bg-slate-900/75 p-1.5 text-white opacity-0 transition group-hover:opacity-100 cursor-pointer"
                aria-label="Phóng to hình ảnh"
              >
                <Maximize2 className="h-4 w-4" />
              </button>
            </div>
            {alt && (
              <figcaption className="mt-1.5 text-xs italic text-slate-500">
                {alt}
              </figcaption>
            )}
          </figure>
        );
      },
    }),
    [],
  );

  return (
    <>
      <div className={cn('space-y-4 text-[15px] leading-7 text-slate-700', className)}>
        <ReactMarkdown
          remarkPlugins={preserveLineBreaks ? PLUGINS_LINE_BREAKS : PLUGINS_DEFAULT}
          rehypePlugins={REHYPE_PLUGINS}
          components={components}
        >
          {content}
        </ReactMarkdown>
      </div>

      {/* Lightbox phóng to ảnh */}
      {zoomedImg && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/80 p-4 backdrop-blur-xs"
          onClick={() => setZoomedImg(null)}
        >
          <button
            type="button"
            onClick={() => setZoomedImg(null)}
            className="absolute top-4 right-4 rounded-full bg-white/15 p-2 text-white hover:bg-white/25 cursor-pointer"
            aria-label="Đóng ảnh phóng to"
          >
            <X className="h-6 w-6" />
          </button>
          <img
            src={zoomedImg.src}
            alt={zoomedImg.alt}
            className="max-h-[88vh] max-w-[92vw] rounded-2xl bg-white object-contain shadow-2xl"
            onClick={(e) => e.stopPropagation()}
          />
        </div>
      )}
    </>
  );
});
