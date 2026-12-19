import { useState, type FormEvent } from 'react';
import { Button } from '@/components/ui/Button';
import { Input } from '@/components/ui/Input';
import { Modal } from '@/components/ui/Modal';
import { useToast } from '@/components/ui/useToast';
import { getErrorMessage } from '@/lib/utils';
import { useManageAccount } from '../hooks/useTeacher';

interface ResetPasswordModalProps {
  target: { id: string; username: string; full_name: string } | null;
  onClose: () => void;
}

export function ResetPasswordModal({ target, onClose }: ResetPasswordModalProps) {
  const { toast } = useToast();
  const manageMutation = useManageAccount();
  const [tempPassword, setTempPassword] = useState('');

  const handleSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (!target) return;
    if (tempPassword.length < 8) {
      toast({
        variant: 'error',
        title: 'Mật khẩu tạm quá ngắn',
        description: 'Vui lòng nhập mật khẩu tạm tối thiểu 8 ký tự.',
      });
      return;
    }

    try {
      await manageMutation.mutateAsync({
        target_user_id: target.id,
        action: 'reset_password',
        temporary_password: tempPassword,
      });
      toast({
        variant: 'success',
        title: 'Đã đặt lại mật khẩu tạm',
        description: `Tài khoản @${target.username} sẽ phải đổi mật khẩu ở lần đăng nhập kế tiếp.`,
      });
      setTempPassword('');
      onClose();
    } catch (err) {
      toast({
        variant: 'error',
        title: 'Đặt lại mật khẩu thất bại',
        description: getErrorMessage(err),
      });
    }
  };

  return (
    <Modal
      open={Boolean(target)}
      onClose={() => {
        setTempPassword('');
        onClose();
      }}
      title="Đặt lại mật khẩu tạm"
      description={
        target ? `Tài khoản: ${target.full_name} (@${target.username})` : undefined
      }
    >
      <form onSubmit={(e) => void handleSubmit(e)} className="space-y-4">
        <Input
          label="Mật khẩu tạm mới"
          type="text"
          placeholder="Nhập mật khẩu tạm tối thiểu 8 ký tự"
          helperText="Hệ thống sẽ tự động yêu cầu người dùng đổi sang mật khẩu cá nhân sau khi đăng nhập."
          value={tempPassword}
          onChange={(e) => setTempPassword(e.target.value)}
        />
        <div className="flex justify-end gap-2">
          <Button type="button" variant="outline" onClick={onClose}>
            Hủy
          </Button>
          <Button type="submit" variant="primary" isLoading={manageMutation.isPending}>
            Xác nhận đặt lại
          </Button>
        </div>
      </form>
    </Modal>
  );
}
