import { NotebookPen, Save } from 'lucide-react';
import { useEffect, useState } from 'react';
import { Button } from '@/components/ui/Button';
import { Card, CardContent, CardHeader } from '@/components/ui/Card';
import { useToast } from '@/components/ui/useToast';
import { formatDateTimeVN, getErrorMessage } from '@/lib/utils';
import { useSaveLessonNote } from '../hooks/useLibrary';

interface LessonNotesPanelProps {
  lessonId: string;
  initialContent: string;
  updatedAt: string | null;
}

export function LessonNotesPanel({
  lessonId,
  initialContent,
  updatedAt,
}: LessonNotesPanelProps) {
  const { toast } = useToast();
  const saveMutation = useSaveLessonNote();
  const [content, setContent] = useState(initialContent);

  useEffect(() => {
    setContent(initialContent);
  }, [lessonId, initialContent]);

  const handleSave = async () => {
    try {
      await saveMutation.mutateAsync({ lessonId, content });
      toast({
        variant: 'success',
        title: 'Đã lưu ghi chú cá nhân',
      });
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Không thể lưu ghi chú',
        description: getErrorMessage(err),
      });
    }
  };

  return (
    <Card>
      <CardHeader className="py-3.5">
        <div className="flex items-center gap-2">
          <NotebookPen className="h-4 w-4 text-amber-500" />
          <h3 className="text-sm font-bold text-slate-900">Ghi chú cá nhân</h3>
        </div>
        {updatedAt && (
          <span className="text-[11px] text-slate-400">Lưu: {formatDateTimeVN(updatedAt)}</span>
        )}
      </CardHeader>
      <CardContent className="space-y-3 pt-3">
        <textarea
          rows={5}
          value={content}
          onChange={(e) => setContent(e.target.value)}
          placeholder="Ghi lại công thức, thẻ HTML/CSS hay lỗi mình dễ nhầm trong bài này... (Chỉ riêng em nhìn thấy)"
          className="w-full rounded-xl border border-slate-200 bg-amber-50/30 p-3 text-sm text-slate-800 placeholder:text-slate-400 focus:border-indigo-400 focus:bg-white focus:outline-none focus:ring-2 focus:ring-indigo-100"
        />
        <div className="flex justify-end">
          <Button
            size="sm"
            variant="secondary"
            isLoading={saveMutation.isPending}
            leftIcon={<Save className="h-3.5 w-3.5" />}
            onClick={() => void handleSave()}
          >
            Lưu ghi chú
          </Button>
        </div>
      </CardContent>
    </Card>
  );
}
