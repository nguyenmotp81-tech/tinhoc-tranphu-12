import { ArrowLeft, Sparkles } from 'lucide-react';
import { Link } from 'react-router-dom';
import { Button } from '@/components/ui/Button';
import { Card, CardContent } from '@/components/ui/Card';

interface ComingSoonPageProps {
  title: string;
  description: string;
  backTo: string;
  backLabel?: string;
}

export function ComingSoonPage({
  title,
  description,
  backTo,
  backLabel = 'Quay lại trang chủ',
}: ComingSoonPageProps) {
  return (
    <Card className="mx-auto max-w-2xl overflow-hidden">
      <div className="h-2 bg-gradient-to-r from-blue-600 via-indigo-600 to-amber-400" />
      <CardContent className="flex flex-col items-center py-12 text-center">
        <div className="mb-4 flex h-14 w-14 items-center justify-center rounded-2xl bg-gradient-to-br from-blue-600 to-indigo-600 text-amber-300 shadow-lg shadow-indigo-200">
          <Sparkles className="h-7 w-7" />
        </div>
        <span className="rounded-full bg-amber-100 px-3 py-1 text-xs font-semibold text-amber-800">
          Giai đoạn tiếp theo
        </span>
        <h1 className="mt-3 text-2xl font-bold text-slate-900">{title}</h1>
        <p className="mt-2 max-w-md text-sm text-slate-600">{description}</p>
        <Link to={backTo} className="mt-6">
          <Button variant="primary" leftIcon={<ArrowLeft className="h-4 w-4" />}>
            {backLabel}
          </Button>
        </Link>
      </CardContent>
    </Card>
  );
}
