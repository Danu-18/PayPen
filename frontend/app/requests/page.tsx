'use client';

import React, { useState } from 'react';
import { AuthGuard } from '@/src/components/auth/AuthGuard';
import { AppShell } from '@/src/components/layout/AppShell';
import { useAppSelector } from '@/src/redux/hooks';
import {
  useGetMoneyRequestsQuery,
  useCreateMoneyRequestMutation,
  useAcceptMoneyRequestMutation,
  useRejectMoneyRequestMutation,
  useCancelMoneyRequestMutation,
} from '@/src/redux/api/moneyRequestsApi';
import { MoneyRequestItem, MoneyRequestStatus } from '@/src/types';
import { Card, CardContent } from '@/src/components/ui/Card';
import { Button } from '@/src/components/ui/Button';
import { Input } from '@/src/components/ui/Input';
import { Badge } from '@/src/components/ui/Badge';
import { Modal } from '@/src/components/ui/Modal';
import { EmptyState } from '@/src/components/ui/EmptyState';
import { Skeleton } from '@/src/components/ui/Skeleton';
import { CurrencyDisplay } from '@/src/components/ui/CurrencyDisplay';
import { toast } from 'sonner';
import {
  HandCoins,
  Plus,
  Check,
  X,
  Ban,
  ArrowDownLeft,
  ArrowUpRight,
  Clock,
  Lock,
  Mail,
  MessageSquare,
} from 'lucide-react';

function statusBadgeVariant(status: MoneyRequestStatus): 'warning' | 'success' | 'danger' | 'neutral' {
  switch (status) {
    case 'pending':
      return 'warning';
    case 'accepted':
      return 'success';
    case 'rejected':
      return 'danger';
    default:
      return 'neutral';
  }
}

export default function RequestsPage() {
  const { user, token } = useAppSelector((state) => state.auth);
  const { data, isLoading } = useGetMoneyRequestsQuery(undefined, {
    skip: !token || user?.role === 'admin',
    pollingInterval: 30000,
  });

  const [createRequest, { isLoading: isCreating }] = useCreateMoneyRequestMutation();
  const [acceptRequest, { isLoading: isAccepting }] = useAcceptMoneyRequestMutation();
  const [rejectRequest, { isLoading: isRejecting }] = useRejectMoneyRequestMutation();
  const [cancelRequest, { isLoading: isCancelling }] = useCancelMoneyRequestMutation();

  const [activeTab, setActiveTab] = useState<'incoming' | 'outgoing'>('incoming');

  // Create modal state
  const [createOpen, setCreateOpen] = useState(false);
  const [payerEmail, setPayerEmail] = useState('');
  const [amountPkr, setAmountPkr] = useState('');
  const [note, setNote] = useState('');

  // Accept MPIN modal state
  const [acceptTarget, setAcceptTarget] = useState<MoneyRequestItem | null>(null);
  const [mpin, setMpin] = useState('');

  React.useEffect(() => {
    if (user?.role === 'admin') {
      window.location.replace('/admin');
    }
  }, [user]);

  const incoming = data?.incoming ?? [];
  const outgoing = data?.outgoing ?? [];
  const pendingCount = data?.pending_incoming_count ?? 0;

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    const parsed = parseFloat(amountPkr);
    if (isNaN(parsed) || parsed <= 0) {
      toast.error('Enter a valid amount in PKR.');
      return;
    }

    try {
      const res = await createRequest({
        payer_email: payerEmail.trim(),
        amount: Math.round(parsed * 100),
        note: note.trim() || undefined,
      }).unwrap();

      toast.success(res.message || 'Money request sent!');
      setCreateOpen(false);
      setPayerEmail('');
      setAmountPkr('');
      setNote('');
      setActiveTab('outgoing');
    } catch (err: unknown) {
      const apiErr = err as { data?: { message?: string; errors?: Record<string, string[]> } };
      const firstErr = apiErr.data?.errors ? Object.values(apiErr.data.errors)[0]?.[0] : undefined;
      toast.error(firstErr || apiErr.data?.message || 'Could not create money request.');
    }
  };

  const handleAccept = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!acceptTarget) return;
    if (!/^\d{4}$/.test(mpin)) {
      toast.error('Please enter your 4-digit MPIN.');
      return;
    }

    const idempotencyKey =
      typeof crypto !== 'undefined' && crypto.randomUUID
        ? crypto.randomUUID()
        : `${Date.now()}-${Math.random().toString(36).slice(2)}`;

    try {
      const res = await acceptRequest({
        id: acceptTarget.id,
        mpin,
        idempotencyKey,
      }).unwrap();

      toast.success(res.message || 'Payment completed!');
      setAcceptTarget(null);
      setMpin('');
    } catch (err: unknown) {
      const apiErr = err as { data?: { message?: string } };
      toast.error(apiErr.data?.message || 'Failed to accept money request.');
    }
  };

  const handleReject = async (item: MoneyRequestItem) => {
    try {
      const res = await rejectRequest(item.id).unwrap();
      toast.success(res.message || 'Request rejected.');
    } catch (err: unknown) {
      const apiErr = err as { data?: { message?: string } };
      toast.error(apiErr.data?.message || 'Failed to reject request.');
    }
  };

  const handleCancel = async (item: MoneyRequestItem) => {
    try {
      const res = await cancelRequest(item.id).unwrap();
      toast.success(res.message || 'Request cancelled.');
    } catch (err: unknown) {
      const apiErr = err as { data?: { message?: string } };
      toast.error(apiErr.data?.message || 'Failed to cancel request.');
    }
  };

  const list = activeTab === 'incoming' ? incoming : outgoing;

  return (
    <AuthGuard>
      <AppShell>
        <div className="max-w-4xl mx-auto space-y-6">
          {/* Header */}
          <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
            <div>
              <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Money Requests</h1>
              <p className="text-sm text-slate-500 mt-1">
                Request payments from peers or approve incoming Request-to-Pay transfers with MPIN
              </p>
            </div>

            <Button onClick={() => setCreateOpen(true)} leftIcon={<Plus className="w-4 h-4" />}>
              Request Money
            </Button>
          </div>

          {/* Tabs */}
          <div className="flex items-center gap-2 bg-white p-1.5 rounded-2xl border border-slate-200 w-fit">
            <button
              type="button"
              onClick={() => setActiveTab('incoming')}
              className={`flex items-center gap-2 px-4 py-2 rounded-xl text-sm font-semibold transition-all cursor-pointer ${
                activeTab === 'incoming'
                  ? 'bg-emerald-600 text-white shadow-xs'
                  : 'text-slate-600 hover:bg-slate-100'
              }`}
            >
              <ArrowDownLeft className="w-4 h-4" />
              <span>Incoming</span>
              {pendingCount > 0 && (
                <span
                  className={`px-1.5 py-0.5 text-[10px] font-bold rounded-full ${
                    activeTab === 'incoming' ? 'bg-white/25 text-white' : 'bg-rose-100 text-rose-700'
                  }`}
                >
                  {pendingCount}
                </span>
              )}
            </button>
            <button
              type="button"
              onClick={() => setActiveTab('outgoing')}
              className={`flex items-center gap-2 px-4 py-2 rounded-xl text-sm font-semibold transition-all cursor-pointer ${
                activeTab === 'outgoing'
                  ? 'bg-emerald-600 text-white shadow-xs'
                  : 'text-slate-600 hover:bg-slate-100'
              }`}
            >
              <ArrowUpRight className="w-4 h-4" />
              <span>Outgoing ({outgoing.length})</span>
            </button>
          </div>

          {/* Requests List */}
          {isLoading ? (
            <div className="space-y-3">
              <Skeleton className="h-24 w-full rounded-2xl" />
              <Skeleton className="h-24 w-full rounded-2xl" />
            </div>
          ) : list.length === 0 ? (
            <Card className="border-slate-200">
              <CardContent className="py-12">
                <EmptyState
                  icon={<HandCoins className="w-7 h-7 text-slate-400" />}
                  title={activeTab === 'incoming' ? 'No Incoming Requests' : 'No Outgoing Requests'}
                  description={
                    activeTab === 'incoming'
                      ? 'When another PayPen user requests money from you, it will appear here.'
                      : 'Click "Request Money" to send a payment request to another PayPen user.'
                  }
                />
              </CardContent>
            </Card>
          ) : (
            <div className="space-y-3">
              {list.map((req) => {
                const counterparty = activeTab === 'incoming' ? req.requester : req.payer;
                return (
                  <Card key={req.id} className="border-slate-200 shadow-xs hover:border-slate-300 transition-colors">
                    <CardContent className="p-5 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                      <div className="space-y-1.5 min-w-0">
                        <div className="flex items-center gap-2.5 flex-wrap">
                          <span className="font-semibold text-slate-900 text-sm">
                            {counterparty?.name || 'PayPen User'}
                          </span>
                          <span className="text-xs text-slate-400">{counterparty?.email}</span>
                          <Badge variant={statusBadgeVariant(req.status)}>{req.status.toUpperCase()}</Badge>
                        </div>

                        {req.note && (
                          <p className="text-xs text-slate-600 italic">&ldquo;{req.note}&rdquo;</p>
                        )}

                        <div className="flex items-center gap-3 text-[11px] text-slate-400">
                          <span className="flex items-center gap-1">
                            <Clock className="w-3 h-3" />
                            Created {new Date(req.created_at).toLocaleString()}
                          </span>
                          {req.status === 'pending' && (
                            <span>Expires {new Date(req.expires_at).toLocaleString()}</span>
                          )}
                        </div>
                      </div>

                      <div className="flex items-center justify-between sm:justify-end gap-4 shrink-0">
                        <div className="text-right">
                          <p className="text-[10px] uppercase font-bold text-slate-400">Requested</p>
                          <CurrencyDisplay
                            amountMinor={req.amount}
                            className="text-lg font-bold text-slate-900"
                          />
                        </div>

                        {req.status === 'pending' && activeTab === 'incoming' && (
                          <div className="flex items-center gap-2">
                            <Button
                              size="sm"
                              onClick={() => {
                                setAcceptTarget(req);
                                setMpin('');
                              }}
                              leftIcon={<Check className="w-3.5 h-3.5" />}
                            >
                              Pay
                            </Button>
                            <Button
                              size="sm"
                              variant="outline"
                              onClick={() => handleReject(req)}
                              isLoading={isRejecting}
                              leftIcon={<X className="w-3.5 h-3.5" />}
                            >
                              Reject
                            </Button>
                          </div>
                        )}

                        {req.status === 'pending' && activeTab === 'outgoing' && (
                          <Button
                            size="sm"
                            variant="outline"
                            onClick={() => handleCancel(req)}
                            isLoading={isCancelling}
                            leftIcon={<Ban className="w-3.5 h-3.5" />}
                          >
                            Cancel
                          </Button>
                        )}
                      </div>
                    </CardContent>
                  </Card>
                );
              })}
            </div>
          )}
        </div>

        {/* Create Money Request Modal */}
        <Modal
          isOpen={createOpen}
          onClose={() => setCreateOpen(false)}
          title="Request Money"
          description="Send a Request-to-Pay notification to another PayPen user (valid for 48 hours)."
        >
          <form onSubmit={handleCreate} className="space-y-4">
            <Input
              label="Payer Email Address"
              type="email"
              placeholder="bob@paypen.test"
              value={payerEmail}
              onChange={(e) => setPayerEmail(e.target.value)}
              leftIcon={<Mail className="w-4 h-4 text-slate-400" />}
              required
            />
            <Input
              label="Amount (PKR)"
              type="number"
              step="any"
              min="1"
              placeholder="2500"
              value={amountPkr}
              onChange={(e) => setAmountPkr(e.target.value)}
              required
            />
            <Input
              label="Note (Optional)"
              type="text"
              maxLength={255}
              placeholder="Dinner split, invoice #12, etc."
              value={note}
              onChange={(e) => setNote(e.target.value)}
              leftIcon={<MessageSquare className="w-4 h-4 text-slate-400" />}
            />

            <div className="flex justify-end gap-2 pt-2">
              <Button type="button" variant="outline" onClick={() => setCreateOpen(false)}>
                Cancel
              </Button>
              <Button type="submit" isLoading={isCreating}>
                Send Request
              </Button>
            </div>
          </form>
        </Modal>

        {/* Accept Request MPIN Modal */}
        <Modal
          isOpen={Boolean(acceptTarget)}
          onClose={() => setAcceptTarget(null)}
          title="Authorize Payment Request"
          description={
            acceptTarget
              ? `Pay PKR ${acceptTarget.formatted_amount} to ${acceptTarget.requester?.name || acceptTarget.requester?.email} (standard 1.5% transfer fee applies).`
              : ''
          }
        >
          <form onSubmit={handleAccept} className="space-y-4">
            <Input
              label="Enter 4-Digit MPIN"
              type="password"
              inputMode="numeric"
              maxLength={4}
              placeholder="••••"
              value={mpin}
              onChange={(e) => setMpin(e.target.value.replace(/\D/g, '').slice(0, 4))}
              leftIcon={<Lock className="w-4 h-4 text-slate-400" />}
              required
            />

            <div className="flex justify-end gap-2 pt-2">
              <Button type="button" variant="outline" onClick={() => setAcceptTarget(null)}>
                Cancel
              </Button>
              <Button type="submit" isLoading={isAccepting}>
                Confirm & Pay
              </Button>
            </div>
          </form>
        </Modal>
      </AppShell>
    </AuthGuard>
  );
}
