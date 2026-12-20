import { MarkdownRenderer } from '@/components/common/MarkdownRenderer';
import { cn } from '@/lib/utils';

interface OptionTextProps {
  text: string;
  className?: string;
}

/**
 * Nội dung một phương án / một ý Đúng-Sai.
 * Phương án có khối mã (```sql ...```) hiển thị bằng Markdown để giữ thụt lề;
 * phương án thường giữ nguyên văn bản, chỉ giữ xuống dòng (không diễn giải Markdown,
 * tránh "4." bị hiểu thành danh sách).
 */
export function OptionText({ text, className }: OptionTextProps) {
  if (text.includes('```')) {
    return <MarkdownRenderer preserveLineBreaks content={text} className={cn('min-w-0 flex-1 space-y-2', className)} />;
  }
  return <span className={cn('whitespace-pre-line', className)}>{text}</span>;
}
