'use client';

import React, { Suspense, useEffect, useState } from 'react';
import Link from 'next/link';
import { useSearchParams } from 'next/navigation';
import { AuthGuard } from '@/src/components/auth/AuthGuard';
import { AppShell } from '@/src/components/layout/AppShell';
import {
  useGetReconciliationQuery,
  useGetAdminUsersQuery,
  useUpdateWalletStatusMutation,
  useGetAdminTransactionsQuery,
  useReverseTransactionMutation,
  useGetRiskAlertsQuery,
  useDismissRiskAlertMutation,
  useGetSystemSettingsQuery,
  useUpdateSystemSettingsMutation,
  useGetAuditLogsQuery,
} from '@/src/redux/api/adminApi';
import { useAppSelector } from '@/src/redux/hooks';
import { AdminUserItem, Transaction } from '@/src/types';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '@/src/components/ui/Card';
import { Badge } from '@/src/components/ui/Badge';
import { Button } from '@/src/components/ui/Button';
import { Input } from '@/src/components/ui/Input';
import { Modal } from '@/src/components/ui/Modal';
import { Skeleton } from '@/src/components/ui/Skeleton';
import { EmptyState } from '@/src/components/ui/EmptyState';
import { toast } from 'sonner';
import {
  ShieldCheck,
  ShieldAlert,
  RefreshCw,
  Coins,
  ArrowDownToLine,
  Receipt,
  Scale,
  CheckCircle2,
  AlertTriangle,
  ArrowLeft,
  Users,
  History,
  Settings,
  FileText,
  Search,
  Snowflake,
  Unlock,
  RotateCcw,
  Check,
  Save,
  Building2,
} from 'lucide-react';

type AdminTab = 'reconciliation' | 'users' | 'transactions' | 'risk' | 'settings';

const VALID_TABS: AdminTab[] = ['reconciliation', 'users', 'transactions', 'risk', 'settings'];

const SECTION_META: Record<AdminTab, { title: string; subtitle: string }> = {
  reconciliation: {
    title: 'Reconciliation & Overview',
    subtitle: 'Real-time mathematical verification of double-entry ledger parity across all institutional wallets',
  },
  users: {
    title: 'Users & Wallets',
    subtitle: 'Inspect customer wallets and manage compliance freeze/unfreeze controls with mandatory audit reasons',
  },
  transactions: {
    title: 'Transactions & Reversals',
    subtitle: 'Monitor platform-wide ledger movements and execute authorized double-entry reversals',
  },
  risk: {
    title: 'Risk Alerts',
    subtitle: 'Review and resolve transactions automatically flagged by velocity and high-value fraud rules',
  },
  settings: {
    title: 'System Limits & Audit Logs',
    subtitle: 'Configure platform fees, transfer and monthly receive limits, and inspect the immutable audit trail',
  },
};

function AdminPageContent() {
  const searchParams = useSearchParams();
  const { user, token } = useAppSelector((state) => state.auth);
  const isAdmin = Boolean(token && user?.role === 'admin');

  const rawTab = searchParams.get('tab') as AdminTab | null;
  const activeTab: AdminTab = rawTab && VALID_TABS.includes(rawTab) ? rawTab : 'reconciliation';

  // Reconciliation
  const {
    data: reconData,
    isLoading: reconLoading,
    isFetching: reconFetching,
    refetch: refetchRecon,
  } = useGetReconciliationQuery(undefined, { skip: !isAdmin });

  // Users & Wallets
  const [userSearch, setUserSearch] = useState('');
  const [userStatusFilter, setUserStatusFilter] = useState('all');
  const [userPage, setUserPage] = useState(1);
  const { data: usersData, isLoading: usersLoading } = useGetAdminUsersQuery(
    { search: userSearch || undefined, status: userStatusFilter, page: userPage },
    { skip: !isAdmin || activeTab !== 'users' }
  );
  const [updateWalletStatus, { isLoading: isTogglingWallet }] = useUpdateWalletStatusMutation();
  const [walletModalTarget, setWalletModalTarget] = useState<AdminUserItem | null>(null);
  const [walletReason, setWalletReason] = useState('');

  // Transactions & Reversals
  const [txSearch, setTxSearch] = useState('');
  const [txType, setTxType] = useState('all');
  const [txStatus, setTxStatus] = useState('all');
  const [txPage, setTxPage] = useState(1);
  const { data: txData, isLoading: txLoading } = useGetAdminTransactionsQuery(
    { search: txSearch || undefined, type: txType, status: txStatus, page: txPage },
    { skip: !isAdmin || activeTab !== 'transactions' }
  );
  const [reverseTx, { isLoading: isReversing }] = useReverseTransactionMutation();
  const [reverseTarget, setReverseTarget] = useState<Transaction | null>(null);
  const [reverseReason, setReverseReason] = useState('');

  // Risk Alerts
  const [riskPage, setRiskPage] = useState(1);
  const { data: riskData, isLoading: riskLoading } = useGetRiskAlertsQuery(
    { page: riskPage },
    { skip: !isAdmin || activeTab !== 'risk' }
  );
  const [dismissAlert, { isLoading: isDismissing }] = useDismissRiskAlertMutation();

  // Settings & Audit Logs
  const { data: settingsData, isLoading: settingsLoading } = useGetSystemSettingsQuery(undefined, {
    skip: !isAdmin || activeTab !== 'settings',
  });
  const [updateSettings, { isLoading: isSavingSettings }] = useUpdateSystemSettingsMutation();
  const [feePct, setFeePct] = useState('1.5');
  const [maxSinglePkr, setMaxSinglePkr] = useState('50000');
  const [dailyLimitPkr, setDailyLimitPkr] = useState('100000');
  const [fraudThresholdPkr, setFraudThresholdPkr] = useState('25000');
  const [monthlyReceivePkr, setMonthlyReceivePkr] = useState('400000');

  const [auditPage, setAuditPage] = useState(1);
  const { data: auditData, isLoading: auditLoading } = useGetAuditLogsQuery(
    { page: auditPage },
    { skip: !isAdmin || activeTab !== 'settings' }
  );

  useEffect(() => {
    if (settingsData?.settings) {
      const s = settingsData.settings;
      setFeePct(s.fee_percentage);
      setMaxSinglePkr(String(Number(s.max_single_transfer_minor) / 100));
      setDailyLimitPkr(String(Number(s.daily_transfer_limit_minor) / 100));
      setFraudThresholdPkr(String(Number(s.fraud_flag_threshold_minor) / 100));
      setMonthlyReceivePkr(String(Number(s.monthly_receive_limit_minor) / 100));
    }
  }, [settingsData]);

  const report = reconData?.data;
  const isBalanced = report?.is_balanced;

  const handleRefreshRecon = async () => {
    try {
      await refetchRecon().unwrap();
      toast.success('Liquidity reconciliation audit refreshed');
    } catch {
      toast.error('Failed to refresh reconciliation audit');
    }
  };

  const handleWalletToggleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!walletModalTarget?.wallet) return;
    if (walletReason.trim().length < 3) {
      toast.error('Please enter a mandatory reason (minimum 3 characters).');
      return;
    }

    const nextStatus = walletModalTarget.wallet.status === 'active' ? 'frozen' : 'active';
    try {
      const res = await updateWalletStatus({
        walletId: walletModalTarget.wallet.id,
        status: nextStatus,
        reason: walletReason.trim(),
      }).unwrap();
      toast.success(res.message);
      setWalletModalTarget(null);
      setWalletReason('');
    } catch (err: unknown) {
      const apiErr = err as { data?: { message?: string } };
      toast.error(apiErr.data?.message || 'Failed to update wallet status.');
    }
  };

  const handleReverseSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!reverseTarget) return;
    if (reverseReason.trim().length < 3) {
      toast.error('Please enter a mandatory reversal reason (minimum 3 characters).');
      return;
    }

    try {
      const res = await reverseTx({
        transactionId: reverseTarget.id,
        reason: reverseReason.trim(),
      }).unwrap();
      toast.success(res.message || 'Transaction reversed successfully.');
      setReverseTarget(null);
      setReverseReason('');
    } catch (err: unknown) {
      const apiErr = err as { data?: { message?: string } };
      toast.error(apiErr.data?.message || 'Reversal failed.');
    }
  };

  const handleDismissRisk = async (tx: Transaction) => {
    try {
      const res = await dismissAlert({ transactionId: tx.id }).unwrap();
      toast.success(res.message || 'Risk alert dismissed.');
    } catch (err: unknown) {
      const apiErr = err as { data?: { message?: string } };
      toast.error(apiErr.data?.message || 'Failed to dismiss alert.');
    }
  };

  const handleSaveSettings = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const res = await updateSettings({
        fee_percentage: parseFloat(feePct),
        max_single_transfer_minor: Math.round(parseFloat(maxSinglePkr) * 100),
        daily_transfer_limit_minor: Math.round(parseFloat(dailyLimitPkr) * 100),
        fraud_flag_threshold_minor: Math.round(parseFloat(fraudThresholdPkr) * 100),
        monthly_receive_limit_minor: Math.round(parseFloat(monthlyReceivePkr) * 100),
      }).unwrap();
      toast.success(res.message || 'System limits saved and logged.');
    } catch (err: unknown) {
      const apiErr = err as { data?: { message?: string } };
      toast.error(apiErr.data?.message || 'Failed to save system settings.');
    }
  };

  const section = SECTION_META[activeTab];

  return (
    <>
      {user?.role !== 'admin' ? (
        <div className="max-w-md mx-auto text-center py-16 space-y-4">
          <div className="w-16 h-16 rounded-full bg-rose-100 text-rose-600 flex items-center justify-center mx-auto shadow-xs">
            <ShieldAlert className="w-8 h-8" />
          </div>
          <h1 className="text-2xl font-bold text-slate-900">Restricted Access</h1>
          <p className="text-sm text-slate-500">
            This portal is strictly restricted to PayPen System Administrators.
          </p>
          <div className="pt-2">
            <Link href="/dashboard">
              <Button variant="outline" size="md" leftIcon={<ArrowLeft className="w-4 h-4" />}>
                Back to Dashboard
              </Button>
            </Link>
          </div>
        </div>
      ) : (
        <div className="max-w-7xl mx-auto space-y-6">
          {/* Header */}
          <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
            <div>
              <div className="flex items-center gap-2.5">
                <h1 className="text-2xl font-bold text-slate-900 tracking-tight">
                  {section.title}
                </h1>
                <Badge variant="danger">Admin Portal</Badge>
              </div>
              <p className="text-sm text-slate-500 mt-1">{section.subtitle}</p>
            </div>

            {activeTab === 'reconciliation' && (
              <Button
                variant="outline"
                size="sm"
                onClick={handleRefreshRecon}
                isLoading={reconFetching}
                leftIcon={<RefreshCw className={`w-4 h-4 ${reconFetching ? 'animate-spin' : ''}`} />}
              >
                Re-Run Audit
              </Button>
            )}
          </div>

            {/* TAB 1: RECONCILIATION & OVERVIEW */}
            {activeTab === 'reconciliation' && (
              <div className="space-y-6">
                {reconLoading ? (
                  <Skeleton className="w-full h-24 rounded-2xl" />
                ) : isBalanced ? (
                  <div className="p-5 rounded-2xl bg-emerald-50 border border-emerald-200/80 text-emerald-950 flex flex-col sm:flex-row sm:items-center justify-between gap-4 shadow-xs">
                    <div className="flex items-center gap-3.5">
                      <div className="w-10 h-10 rounded-xl bg-emerald-600 text-white flex items-center justify-center shrink-0">
                        <CheckCircle2 className="w-6 h-6" />
                      </div>
                      <div>
                        <h3 className="text-base font-bold text-emerald-900">
                          LEDGER BALANCED (0.00 PKR DRIFT)
                        </h3>
                        <p className="text-xs text-emerald-700 mt-0.5">
                          Zero mathematical discrepancies across all {report?.wallets_checked} wallets.
                        </p>
                      </div>
                    </div>
                    <div className="text-right text-xs text-emerald-800 font-mono">
                      Checked: {report?.checked_at ? new Date(report.checked_at).toLocaleTimeString() : 'N/A'}
                    </div>
                  </div>
                ) : (
                  <div className="p-5 rounded-2xl bg-rose-50 border border-rose-200 text-rose-950 flex items-start gap-3.5">
                    <div className="w-10 h-10 rounded-xl bg-rose-600 text-white flex items-center justify-center shrink-0">
                      <AlertTriangle className="w-6 h-6" />
                    </div>
                    <div>
                      <h3 className="text-base font-bold text-rose-900">LEDGER IMBALANCE DETECTED</h3>
                      <p className="text-xs text-rose-700 mt-0.5">
                        Drift: PKR {((report?.global_drift || 0) / 100).toFixed(2)}
                      </p>
                    </div>
                  </div>
                )}

                <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-5 gap-4">
                  <Card className="border-slate-200 shadow-xs">
                    <CardContent className="p-5">
                      <div className="flex items-center justify-between">
                        <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">
                          User Circulating Funds
                        </p>
                        <div className="w-8 h-8 rounded-lg bg-emerald-50 text-emerald-600 flex items-center justify-center">
                          <Coins className="w-4 h-4" />
                        </div>
                      </div>
                      <p className="text-2xl font-bold text-slate-900 mt-2.5 tabular-nums">
                        PKR {report?.formatted_circulating_user_funds || '0.00'}
                      </p>
                      <p className="text-[11px] text-slate-400 mt-1">Aggregated customer balances</p>
                    </CardContent>
                  </Card>

                  <Card className="border-slate-200 shadow-xs">
                    <CardContent className="p-5">
                      <div className="flex items-center justify-between">
                        <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">
                          Biller Settlements
                        </p>
                        <div className="w-8 h-8 rounded-lg bg-violet-50 text-violet-600 flex items-center justify-center">
                          <Building2 className="w-4 h-4" />
                        </div>
                      </div>
                      <p className="text-2xl font-bold text-slate-900 mt-2.5 tabular-nums">
                        PKR {report?.formatted_biller_settlements || '0.00'}
                      </p>
                      <p className="text-[11px] text-slate-400 mt-1">Aggregated utility biller wallets</p>
                    </CardContent>
                  </Card>

                  <Card className="border-slate-200 shadow-xs">
                    <CardContent className="p-5">
                      <div className="flex items-center justify-between">
                        <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">
                          Platform Fee Revenue
                        </p>
                        <div className="w-8 h-8 rounded-lg bg-amber-50 text-amber-600 flex items-center justify-center">
                          <Receipt className="w-4 h-4" />
                        </div>
                      </div>
                      <p className="text-2xl font-bold text-slate-900 mt-2.5 tabular-nums">
                        PKR {report?.formatted_platform_fee_revenue || '0.00'}
                      </p>
                      <p className="text-[11px] text-slate-400 mt-1">Accumulated fee income</p>
                    </CardContent>
                  </Card>

                  <Card className="border-slate-200 shadow-xs">
                    <CardContent className="p-5">
                      <div className="flex items-center justify-between">
                        <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">
                          Total Inbound Deposits
                        </p>
                        <div className="w-8 h-8 rounded-lg bg-indigo-50 text-indigo-600 flex items-center justify-center">
                          <ArrowDownToLine className="w-4 h-4" />
                        </div>
                      </div>
                      <p className="text-2xl font-bold text-slate-900 mt-2.5 tabular-nums">
                        PKR {report?.formatted_total_deposits || '0.00'}
                      </p>
                      <p className="text-[11px] text-slate-400 mt-1">Clearing wallet liability</p>
                    </CardContent>
                  </Card>

                  <Card className="border-slate-200 shadow-xs">
                    <CardContent className="p-5">
                      <div className="flex items-center justify-between">
                        <p className="text-xs font-semibold text-slate-500 uppercase tracking-wider">
                          Global Net Balance
                        </p>
                        <div className="w-8 h-8 rounded-lg bg-slate-100 text-slate-600 flex items-center justify-center">
                          <Scale className="w-4 h-4" />
                        </div>
                      </div>
                      <p
                        className={`text-2xl font-bold mt-2.5 tabular-nums ${
                          report?.global_drift === 0 ? 'text-emerald-600' : 'text-rose-600'
                        }`}
                      >
                        {report?.global_drift === 0 ? '0.00 PKR' : `${(report?.global_drift || 0) / 100} PKR`}
                      </p>
                      <p className="text-[11px] text-slate-400 mt-1">Target: EXACTLY 0.00</p>
                    </CardContent>
                  </Card>
                </div>

                <Card className="border-slate-200 shadow-xs bg-slate-900 text-white">
                  <CardHeader>
                    <div className="flex items-center gap-2">
                      <ShieldCheck className="w-4 h-4 text-emerald-400" />
                      <CardTitle className="text-sm font-semibold text-white">
                        Institutional Accounting Invariants
                      </CardTitle>
                    </div>
                  </CardHeader>
                  <CardContent className="space-y-2.5 text-xs text-slate-300">
                    <div className="font-mono text-xs bg-black/40 p-3 rounded-xl border border-white/10 text-emerald-400 space-y-1">
                      <p>SUM(Wallets.balance) === 0</p>
                      <p>User_Funds + Biller_Settlements + Fee_Revenue === Total_Deposits</p>
                      <p>Ledger entries are strictly append-only; reversals post exact opposite entries.</p>
                    </div>
                  </CardContent>
                </Card>
              </div>
            )}

            {/* TAB 2: USERS & WALLETS */}
            {activeTab === 'users' && (
              <Card className="border-slate-200 shadow-xs">
                <CardHeader>
                  <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                    <div>
                      <CardTitle className="text-base">Customer Accounts & Wallets</CardTitle>
                      <CardDescription>
                        Freeze or unfreeze customer wallets with mandatory audit reasons. Direct balance edits are strictly prohibited.
                      </CardDescription>
                    </div>
                    <div className="flex items-center gap-2">
                      <Input
                        placeholder="Search name, email, wallet..."
                        value={userSearch}
                        onChange={(e) => {
                          setUserSearch(e.target.value);
                          setUserPage(1);
                        }}
                        leftIcon={<Search className="w-4 h-4 text-slate-400" />}
                        className="w-56"
                      />
                      <select
                        value={userStatusFilter}
                        onChange={(e) => {
                          setUserStatusFilter(e.target.value);
                          setUserPage(1);
                        }}
                        className="h-10 rounded-xl border border-slate-200 bg-white px-3 text-xs font-semibold text-slate-700"
                      >
                        <option value="all">All Status</option>
                        <option value="active">Active</option>
                        <option value="frozen">Frozen</option>
                      </select>
                    </div>
                  </div>
                </CardHeader>
                <CardContent>
                  {usersLoading ? (
                    <Skeleton className="h-48 w-full rounded-xl" />
                  ) : (usersData?.users || []).length === 0 ? (
                    <EmptyState
                      icon={<Users className="w-6 h-6 text-slate-400" />}
                      title="No Users Found"
                      description="Adjust your search or status filter."
                    />
                  ) : (
                    <div className="overflow-x-auto">
                      <table className="w-full text-xs text-left">
                        <thead className="bg-slate-50 border-b border-slate-200 text-slate-600 uppercase text-[10px]">
                          <tr>
                            <th className="p-3">Customer</th>
                            <th className="p-3">Wallet ID</th>
                            <th className="p-3 text-right">Balance (Read-Only)</th>
                            <th className="p-3">Status</th>
                            <th className="p-3 text-right">Governance Action</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-slate-100">
                          {usersData!.users.map((u) => (
                            <tr key={u.id} className="hover:bg-slate-50/70">
                              <td className="p-3">
                                <p className="font-semibold text-slate-900">{u.name}</p>
                                <p className="text-slate-500">{u.email}</p>
                              </td>
                              <td className="p-3 font-mono font-semibold text-slate-700">
                                {u.wallet?.wallet_code || 'N/A'}
                              </td>
                              <td className="p-3 text-right font-mono font-bold text-slate-900 tabular-nums">
                                PKR {u.wallet?.formatted_balance || '0.00'}
                              </td>
                              <td className="p-3">
                                <Badge variant={u.wallet?.status === 'active' ? 'success' : 'danger'}>
                                  {(u.wallet?.status || 'unknown').toUpperCase()}
                                </Badge>
                              </td>
                              <td className="p-3 text-right">
                                {u.wallet && (
                                  <Button
                                    size="sm"
                                    variant={u.wallet.status === 'active' ? 'outline' : 'primary'}
                                    onClick={() => {
                                      setWalletModalTarget(u);
                                      setWalletReason('');
                                    }}
                                    leftIcon={
                                      u.wallet.status === 'active' ? (
                                        <Snowflake className="w-3.5 h-3.5 text-rose-600" />
                                      ) : (
                                        <Unlock className="w-3.5 h-3.5" />
                                      )
                                    }
                                  >
                                    {u.wallet.status === 'active' ? 'Freeze Wallet' : 'Unfreeze Wallet'}
                                  </Button>
                                )}
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                      {usersData?.pagination && usersData.pagination.last_page > 1 && (
                        <div className="flex items-center justify-between pt-4">
                          <span className="text-xs text-slate-500">
                            Page {usersData.pagination.current_page} of {usersData.pagination.last_page} (
                            {usersData.pagination.total} users)
                          </span>
                          <div className="flex gap-2">
                            <Button
                              size="sm"
                              variant="outline"
                              disabled={userPage <= 1}
                              onClick={() => setUserPage((p) => Math.max(1, p - 1))}
                            >
                              Previous
                            </Button>
                            <Button
                              size="sm"
                              variant="outline"
                              disabled={userPage >= usersData.pagination.last_page}
                              onClick={() => setUserPage((p) => p + 1)}
                            >
                              Next
                            </Button>
                          </div>
                        </div>
                      )}
                    </div>
                  )}
                </CardContent>
              </Card>
            )}

            {/* TAB 3: TRANSACTIONS & REVERSALS */}
            {activeTab === 'transactions' && (
              <Card className="border-slate-200 shadow-xs">
                <CardHeader>
                  <div className="flex flex-col md:flex-row md:items-center justify-between gap-3">
                    <div>
                      <CardTitle className="text-base">Platform Transactions & Authorized Reversals</CardTitle>
                      <CardDescription>
                        Reversing a completed transaction posts exact opposite DEBIT/CREDIT entries via LedgerService without mutating existing records.
                      </CardDescription>
                    </div>
                    <div className="flex flex-wrap items-center gap-2">
                      <Input
                        placeholder="Search ref or user..."
                        value={txSearch}
                        onChange={(e) => {
                          setTxSearch(e.target.value);
                          setTxPage(1);
                        }}
                        leftIcon={<Search className="w-4 h-4 text-slate-400" />}
                        className="w-48"
                      />
                      <select
                        value={txType}
                        onChange={(e) => {
                          setTxType(e.target.value);
                          setTxPage(1);
                        }}
                        className="h-10 rounded-xl border border-slate-200 bg-white px-2.5 text-xs font-semibold text-slate-700"
                      >
                        <option value="all">All Types</option>
                        <option value="deposit">Deposit</option>
                        <option value="p2p_transfer">P2P Transfer</option>
                        <option value="bill_payment">Bill Payment</option>
                        <option value="money_request">Money Request</option>
                        <option value="reversal">Reversal</option>
                      </select>
                      <select
                        value={txStatus}
                        onChange={(e) => {
                          setTxStatus(e.target.value);
                          setTxPage(1);
                        }}
                        className="h-10 rounded-xl border border-slate-200 bg-white px-2.5 text-xs font-semibold text-slate-700"
                      >
                        <option value="all">All Status</option>
                        <option value="completed">Completed</option>
                        <option value="reversed">Reversed</option>
                        <option value="failed">Failed</option>
                      </select>
                    </div>
                  </div>
                </CardHeader>
                <CardContent>
                  {txLoading ? (
                    <Skeleton className="h-48 w-full rounded-xl" />
                  ) : (txData?.transactions || []).length === 0 ? (
                    <EmptyState
                      icon={<History className="w-6 h-6 text-slate-400" />}
                      title="No Transactions Found"
                      description="No platform transactions match your filter."
                    />
                  ) : (
                    <div className="overflow-x-auto">
                      <table className="w-full text-xs text-left">
                        <thead className="bg-slate-50 border-b border-slate-200 text-slate-600 uppercase text-[10px]">
                          <tr>
                            <th className="p-3">Date / Ref</th>
                            <th className="p-3">Type</th>
                            <th className="p-3">Initiated By</th>
                            <th className="p-3 text-right">Amount</th>
                            <th className="p-3 text-right">Fee</th>
                            <th className="p-3">Status</th>
                            <th className="p-3 text-right">Action</th>
                          </tr>
                        </thead>
                        <tbody className="divide-y divide-slate-100">
                          {txData!.transactions.map((tx) => (
                            <tr key={tx.id} className="hover:bg-slate-50/70">
                              <td className="p-3">
                                <p className="font-mono text-[11px] text-slate-800">{tx.reference_id.slice(0, 12)}…</p>
                                <p className="text-[10px] text-slate-400">
                                  {new Date(tx.created_at).toLocaleString()}
                                </p>
                              </td>
                              <td className="p-3">
                                <Badge variant="neutral">{tx.type.replace('_', ' ')}</Badge>
                              </td>
                              <td className="p-3">
                                <p className="font-semibold text-slate-800">{tx.initiated_by?.name || 'System'}</p>
                                <p className="text-[11px] text-slate-400">{tx.description}</p>
                              </td>
                              <td className="p-3 text-right font-mono font-bold text-slate-900 tabular-nums">
                                PKR {tx.formatted_amount}
                              </td>
                              <td className="p-3 text-right font-mono text-slate-600 tabular-nums">
                                PKR {tx.formatted_fee}
                              </td>
                              <td className="p-3">
                                <Badge
                                  variant={
                                    tx.status === 'completed'
                                      ? 'success'
                                      : tx.status === 'reversed'
                                      ? 'warning'
                                      : 'danger'
                                  }
                                >
                                  {tx.status.toUpperCase()}
                                </Badge>
                              </td>
                              <td className="p-3 text-right">
                                {tx.status === 'completed' && tx.type !== 'reversal' ? (
                                  <Button
                                    size="sm"
                                    variant="outline"
                                    onClick={() => {
                                      setReverseTarget(tx);
                                      setReverseReason('');
                                    }}
                                    leftIcon={<RotateCcw className="w-3.5 h-3.5 text-rose-600" />}
                                  >
                                    Reverse
                                  </Button>
                                ) : (
                                  <span className="text-[11px] text-slate-400">—</span>
                                )}
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                      {txData?.pagination && txData.pagination.last_page > 1 && (
                        <div className="flex items-center justify-between pt-4">
                          <span className="text-xs text-slate-500">
                            Page {txData.pagination.current_page} of {txData.pagination.last_page} (
                            {txData.pagination.total} transactions)
                          </span>
                          <div className="flex gap-2">
                            <Button
                              size="sm"
                              variant="outline"
                              disabled={txPage <= 1}
                              onClick={() => setTxPage((p) => Math.max(1, p - 1))}
                            >
                              Previous
                            </Button>
                            <Button
                              size="sm"
                              variant="outline"
                              disabled={txPage >= txData.pagination.last_page}
                              onClick={() => setTxPage((p) => p + 1)}
                            >
                              Next
                            </Button>
                          </div>
                        </div>
                      )}
                    </div>
                  )}
                </CardContent>
              </Card>
            )}

            {/* TAB 4: RISK ALERTS */}
            {activeTab === 'risk' && (
              <Card className="border-slate-200 shadow-xs">
                <CardHeader>
                  <CardTitle className="text-base">Flagged Risk & Fraud Alert Queue</CardTitle>
                  <CardDescription>
                    Transactions automatically flagged for exceeding high-value or velocity thresholds
                  </CardDescription>
                </CardHeader>
                <CardContent>
                  {riskLoading ? (
                    <Skeleton className="h-40 w-full rounded-xl" />
                  ) : (riskData?.alerts || []).length === 0 ? (
                    <EmptyState
                      icon={<ShieldCheck className="w-7 h-7 text-emerald-500" />}
                      title="All Clear — No Open Risk Alerts"
                      description="No transactions are currently flagged for manual review."
                    />
                  ) : (
                    <div className="space-y-3">
                      {riskData!.alerts.map((alert) => (
                        <div
                          key={alert.id}
                          className="p-4 rounded-2xl border border-amber-200 bg-amber-50/50 flex flex-col sm:flex-row sm:items-center justify-between gap-4"
                        >
                          <div className="space-y-1">
                            <div className="flex items-center gap-2 flex-wrap">
                              <Badge variant="warning">FLAGGED</Badge>
                              <span className="font-mono text-xs font-bold text-slate-900">
                                {alert.reference_id.slice(0, 14)}…
                              </span>
                              <span className="text-xs text-slate-500">
                                by {alert.initiated_by?.name || 'User'} ({alert.initiated_by?.email})
                              </span>
                            </div>
                            <p className="text-xs font-semibold text-amber-950">
                              {alert.flag_reason || 'Flagged for administrative review.'}
                            </p>
                            <p className="text-[11px] text-slate-500">
                              Amount: <strong className="font-mono">PKR {alert.formatted_amount}</strong> •{' '}
                              {new Date(alert.created_at).toLocaleString()}
                            </p>
                          </div>

                          <div className="flex items-center gap-2 shrink-0">
                            <Button
                              size="sm"
                              variant="outline"
                              onClick={() => handleDismissRisk(alert)}
                              isLoading={isDismissing}
                              leftIcon={<Check className="w-3.5 h-3.5 text-emerald-600" />}
                            >
                              Dismiss Alert
                            </Button>
                            {alert.status === 'completed' && (
                              <Button
                                size="sm"
                                variant="secondary"
                                onClick={() => {
                                  setReverseTarget(alert);
                                  setReverseReason('');
                                }}
                                leftIcon={<RotateCcw className="w-3.5 h-3.5" />}
                              >
                                Reverse
                              </Button>
                            )}
                          </div>
                        </div>
                      ))}
                      {riskData?.pagination && riskData.pagination.last_page > 1 && (
                        <div className="flex items-center justify-between pt-2">
                          <span className="text-xs text-slate-500">
                            Page {riskData.pagination.current_page} of {riskData.pagination.last_page} (
                            {riskData.pagination.total} alerts)
                          </span>
                          <div className="flex gap-2">
                            <Button
                              size="sm"
                              variant="outline"
                              disabled={riskPage <= 1}
                              onClick={() => setRiskPage((p) => Math.max(1, p - 1))}
                            >
                              Previous
                            </Button>
                            <Button
                              size="sm"
                              variant="outline"
                              disabled={riskPage >= riskData.pagination.last_page}
                              onClick={() => setRiskPage((p) => p + 1)}
                            >
                              Next
                            </Button>
                          </div>
                        </div>
                      )}
                    </div>
                  )}
                </CardContent>
              </Card>
            )}

            {/* TAB 5: SYSTEM LIMITS & AUDIT LOGS */}
            {activeTab === 'settings' && (
              <div className="space-y-6">
                {/* Editable Limits & Fee */}
                <Card className="border-slate-200 shadow-xs">
                  <CardHeader>
                    <CardTitle className="text-base">Platform Limits & Fee Configuration</CardTitle>
                    <CardDescription>
                      Every configuration change is atomically logged in the immutable audit trail.
                    </CardDescription>
                  </CardHeader>
                  <CardContent>
                    {settingsLoading ? (
                      <Skeleton className="h-36 w-full rounded-xl" />
                    ) : (
                      <form onSubmit={handleSaveSettings} className="space-y-4">
                        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
                          <Input
                            label="Platform Fee (%)"
                            type="number"
                            step="0.01"
                            min="0"
                            max="25"
                            value={feePct}
                            onChange={(e) => setFeePct(e.target.value)}
                            required
                          />
                          <Input
                            label="Max Single Transfer (PKR)"
                            type="number"
                            step="1"
                            min="1"
                            value={maxSinglePkr}
                            onChange={(e) => setMaxSinglePkr(e.target.value)}
                            required
                          />
                          <Input
                            label="Daily Transfer Limit (PKR)"
                            type="number"
                            step="1"
                            min="1"
                            value={dailyLimitPkr}
                            onChange={(e) => setDailyLimitPkr(e.target.value)}
                            required
                          />
                          <Input
                            label="Fraud Flag Threshold (PKR)"
                            type="number"
                            step="1"
                            min="1"
                            value={fraudThresholdPkr}
                            onChange={(e) => setFraudThresholdPkr(e.target.value)}
                            required
                          />
                          <Input
                            label="Monthly Incoming Limit (PKR)"
                            type="number"
                            step="1"
                            min="1"
                            value={monthlyReceivePkr}
                            onChange={(e) => setMonthlyReceivePkr(e.target.value)}
                            required
                          />
                        </div>

                        <div className="flex justify-end">
                          <Button
                            type="submit"
                            isLoading={isSavingSettings}
                            leftIcon={<Save className="w-4 h-4" />}
                          >
                            Save Platform Settings
                          </Button>
                        </div>
                      </form>
                    )}
                  </CardContent>
                </Card>

                {/* Read-Only Immutable Audit Log Table */}
                <Card className="border-slate-200 shadow-xs">
                  <CardHeader>
                    <div className="flex items-center justify-between">
                      <div>
                        <CardTitle className="text-base flex items-center gap-2">
                          <FileText className="w-4 h-4 text-slate-500" />
                          <span>Immutable Security & Governance Audit Log</span>
                        </CardTitle>
                        <CardDescription>
                          Append-only compliance trail — records cannot be modified or deleted.
                        </CardDescription>
                      </div>
                      <Badge variant="neutral">Read-Only</Badge>
                    </div>
                  </CardHeader>
                  <CardContent>
                    {auditLoading ? (
                      <Skeleton className="h-48 w-full rounded-xl" />
                    ) : (auditData?.audit_logs || []).length === 0 ? (
                      <EmptyState
                        icon={<FileText className="w-6 h-6 text-slate-400" />}
                        title="No Audit Records Yet"
                        description="Administrative and financial events will appear here."
                      />
                    ) : (
                      <div className="space-y-4">
                        <div className="overflow-x-auto">
                          <table className="w-full text-xs text-left">
                            <thead className="bg-slate-50 border-b border-slate-200 text-slate-600 uppercase text-[10px]">
                              <tr>
                                <th className="p-3">Timestamp</th>
                                <th className="p-3">Action</th>
                                <th className="p-3">Actor</th>
                                <th className="p-3">Target</th>
                                <th className="p-3">Details (New Values)</th>
                              </tr>
                            </thead>
                            <tbody className="divide-y divide-slate-100">
                              {auditData!.audit_logs.map((log) => (
                                <tr key={log.id} className="hover:bg-slate-50/70">
                                  <td className="p-3 font-mono text-[11px] text-slate-500 whitespace-nowrap">
                                    {new Date(log.created_at).toLocaleString()}
                                  </td>
                                  <td className="p-3">
                                    <Badge variant="info">{log.action}</Badge>
                                  </td>
                                  <td className="p-3">
                                    <p className="font-semibold text-slate-800">{log.actor?.name || 'System'}</p>
                                    <p className="text-[10px] text-slate-400">{log.actor?.email}</p>
                                  </td>
                                  <td className="p-3 font-mono text-[11px] text-slate-600">
                                    {log.target_type ? `${log.target_type}#${log.target_id ?? ''}` : 'Global'}
                                  </td>
                                  <td className="p-3 font-mono text-[11px] text-slate-600 max-w-md truncate">
                                    {log.new_values ? JSON.stringify(log.new_values) : '—'}
                                  </td>
                                </tr>
                              ))}
                            </tbody>
                          </table>
                        </div>

                        {auditData?.pagination && auditData.pagination.last_page > 1 && (
                          <div className="flex items-center justify-between pt-2">
                            <span className="text-xs text-slate-500">
                              Page {auditData.pagination.current_page} of {auditData.pagination.last_page} (
                              {auditData.pagination.total} records)
                            </span>
                            <div className="flex gap-2">
                              <Button
                                size="sm"
                                variant="outline"
                                disabled={auditPage <= 1}
                                onClick={() => setAuditPage((p) => Math.max(1, p - 1))}
                              >
                                Previous
                              </Button>
                              <Button
                                size="sm"
                                variant="outline"
                                disabled={auditPage >= auditData.pagination.last_page}
                                onClick={() => setAuditPage((p) => p + 1)}
                              >
                                Next
                              </Button>
                            </div>
                          </div>
                        )}
                      </div>
                    )}
                  </CardContent>
                </Card>
              </div>
            )}
          </div>
        )}

        {/* Freeze / Unfreeze Wallet Modal */}
        <Modal
          isOpen={Boolean(walletModalTarget)}
          onClose={() => setWalletModalTarget(null)}
          title={
            walletModalTarget?.wallet?.status === 'active'
              ? `Freeze Wallet ${walletModalTarget.wallet.wallet_code}`
              : `Unfreeze Wallet ${walletModalTarget?.wallet?.wallet_code || ''}`
          }
          description="A mandatory compliance reason is required and will be permanently recorded in the audit log."
        >
          <form onSubmit={handleWalletToggleSubmit} className="space-y-4">
            <Input
              label="Mandatory Reason"
              placeholder="e.g. Suspected unauthorized access / KYC review cleared"
              value={walletReason}
              onChange={(e) => setWalletReason(e.target.value)}
              required
            />
            <div className="flex justify-end gap-2 pt-2">
              <Button type="button" variant="outline" onClick={() => setWalletModalTarget(null)}>
                Cancel
              </Button>
              <Button type="submit" isLoading={isTogglingWallet}>
                {walletModalTarget?.wallet?.status === 'active' ? 'Confirm Freeze' : 'Confirm Unfreeze'}
              </Button>
            </div>
          </form>
        </Modal>

        {/* Reverse Transaction Modal */}
        <Modal
          isOpen={Boolean(reverseTarget)}
          onClose={() => setReverseTarget(null)}
          title="Authorize Transaction Reversal"
          description={
            reverseTarget
              ? `Reverse PKR ${reverseTarget.formatted_amount} (+ PKR ${reverseTarget.formatted_fee} fee) for Ref ${reverseTarget.reference_id.slice(0, 12)}…. Offsetting DEBIT/CREDIT entries will be posted atomically.`
              : ''
          }
        >
          <form onSubmit={handleReverseSubmit} className="space-y-4">
            <Input
              label="Mandatory Reversal Reason"
              placeholder="e.g. Verified dispute / duplicate chargeback"
              value={reverseReason}
              onChange={(e) => setReverseReason(e.target.value)}
              required
            />
            <div className="flex justify-end gap-2 pt-2">
              <Button type="button" variant="outline" onClick={() => setReverseTarget(null)}>
                Cancel
              </Button>
              <Button type="submit" isLoading={isReversing}>
                Execute Reversal
              </Button>
            </div>
          </form>
        </Modal>
    </>
  );
}

export default function AdminPage() {
  return (
    <AuthGuard>
      <AppShell>
        <Suspense fallback={<Skeleton className="w-full h-64 rounded-2xl" />}>
          <AdminPageContent />
        </Suspense>
      </AppShell>
    </AuthGuard>
  );
}
