'use client';

import React, { useState } from 'react';
import { AuthGuard } from '@/src/components/auth/AuthGuard';
import { AppShell } from '@/src/components/layout/AppShell';
import { useAppSelector } from '@/src/redux/hooks';
import {
  useGetDemoBillsQuery,
  useLazyLookupBillQuery,
  usePayBillMutation,
} from '@/src/redux/api/billsApi';
import { useGetProfileQuery } from '@/src/redux/api/profileApi';
import { BillCategory, Transaction, UtilityBill } from '@/src/types';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '@/src/components/ui/Card';
import { Button } from '@/src/components/ui/Button';
import { Input } from '@/src/components/ui/Input';
import { Badge } from '@/src/components/ui/Badge';
import { CurrencyDisplay } from '@/src/components/ui/CurrencyDisplay';
import { toast } from 'sonner';
import {
  Zap,
  Flame,
  Wifi,
  Smartphone,
  Search,
  CheckCircle2,
  Lock,
  Receipt,
  Calendar,
  BookOpen,
  ChevronDown,
  ChevronUp,
  XCircle,
  ShieldCheck,
} from 'lucide-react';

const CATEGORIES: {
  id: BillCategory;
  label: string;
  biller: string;
  sample: string;
  icon: React.ComponentType<{ className?: string }>;
  color: string;
}[] = [
  {
    id: 'electricity',
    label: 'Electricity',
    biller: 'K-Electric',
    sample: 'KE-1001',
    icon: Zap,
    color: 'text-amber-600 bg-amber-50 border-amber-200',
  },
  {
    id: 'gas',
    label: 'Gas',
    biller: 'SSGC',
    sample: 'SSGC-2001',
    icon: Flame,
    color: 'text-orange-600 bg-orange-50 border-orange-200',
  },
  {
    id: 'internet',
    label: 'Internet',
    biller: 'PTCL',
    sample: 'PTCL-3001',
    icon: Wifi,
    color: 'text-indigo-600 bg-indigo-50 border-indigo-200',
  },
  {
    id: 'mobile_topup',
    label: 'Mobile Top-Up',
    biller: 'Jazz Prepaid',
    sample: 'JAZZ-4001',
    icon: Smartphone,
    color: 'text-rose-600 bg-rose-50 border-rose-200',
  },
];

export default function BillsPage() {
  const { user, wallet, token } = useAppSelector((state) => state.auth);
  const { data: profileData } = useGetProfileQuery(undefined, { skip: !token || user?.role === 'admin' });
  const { data: demoBillsData } = useGetDemoBillsQuery(undefined, { skip: !token || user?.role === 'admin' });
  const [lookupBill, { isFetching: isLookingUp }] = useLazyLookupBillQuery();
  const [payBill, { isLoading: isPaying }] = usePayBillMutation();

  const [category, setCategory] = useState<BillCategory>('electricity');
  const [consumerNumber, setConsumerNumber] = useState('');
  const [selectedBill, setSelectedBill] = useState<UtilityBill | null>(null);
  const [lookupError, setLookupError] = useState<string | null>(null);
  const [mpin, setMpin] = useState('');
  const [payError, setPayError] = useState<string | null>(null);
  const [paidReceipt, setPaidReceipt] = useState<{ bill: UtilityBill; transaction: Transaction } | null>(null);
  const [drawerOpen, setDrawerOpen] = useState(false);

  React.useEffect(() => {
    if (user?.role === 'admin') {
      window.location.replace('/admin');
    }
  }, [user]);

  const activeWallet = profileData?.wallet || wallet || user?.wallet;

  const handleCategoryChange = (cat: BillCategory) => {
    setCategory(cat);
    setSelectedBill(null);
    setLookupError(null);
    setPayError(null);
    setPaidReceipt(null);
    setMpin('');
  };

  const handleLookup = async (e?: React.FormEvent, overrideCat?: BillCategory, overrideConsumer?: string) => {
    e?.preventDefault();
    const targetCat = overrideCat || category;
    const targetConsumer = (overrideConsumer ?? consumerNumber).trim();

    if (!targetConsumer) {
      setLookupError('Please enter a consumer number.');
      return;
    }

    setLookupError(null);
    setPayError(null);
    setPaidReceipt(null);
    setMpin('');

    try {
      const res = await lookupBill({ category: targetCat, consumer_number: targetConsumer }).unwrap();
      setSelectedBill(res.bill);
    } catch (err: unknown) {
      const apiErr = err as { data?: { message?: string } };
      setSelectedBill(null);
      setLookupError(apiErr.data?.message || 'Bill not found for this consumer number.');
    }
  };

  const handleDemoSelect = (bill: UtilityBill) => {
    setCategory(bill.category);
    setConsumerNumber(bill.consumer_number);
    setDrawerOpen(false);
    handleLookup(undefined, bill.category, bill.consumer_number);
  };

  const handlePayBill = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedBill) return;

    if (!/^\d{4}$/.test(mpin)) {
      setPayError('Please enter your 4-digit numeric MPIN.');
      return;
    }

    setPayError(null);

    const idempotencyKey =
      typeof crypto !== 'undefined' && crypto.randomUUID
        ? crypto.randomUUID()
        : `${Date.now()}-${Math.random().toString(36).slice(2)}`;

    try {
      const res = await payBill({
        billId: selectedBill.id,
        mpin,
        idempotencyKey,
      }).unwrap();

      setSelectedBill(res.bill);
      setPaidReceipt({ bill: res.bill, transaction: res.transaction });
      setMpin('');
      toast.success(res.message || 'Utility bill paid successfully!');
    } catch (err: unknown) {
      const apiErr = err as { data?: { message?: string } };
      const msg = apiErr.data?.message || 'Unable to process bill payment.';
      setPayError(msg);
      toast.error(msg);
    }
  };

  const currentCatMeta = CATEGORIES.find((c) => c.id === category) || CATEGORIES[0];

  return (
    <AuthGuard>
      <AppShell>
        <div className="max-w-4xl mx-auto space-y-6">
          {/* Header */}
          <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-4">
            <div>
              <div className="flex items-center gap-2">
                <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Utility Bill Payments</h1>
                <Badge variant="success">Instant Clearing</Badge>
              </div>
              <p className="text-sm text-slate-500 mt-1">
                Pay electricity, gas, internet, and mobile bills directly from your PayPen wallet with zero fees
              </p>
            </div>

            <div className="bg-white border border-slate-200/80 px-4 py-2.5 rounded-2xl shadow-xs flex items-center gap-3">
              <div className="w-8 h-8 rounded-xl bg-emerald-50 text-emerald-600 flex items-center justify-center font-bold text-xs">
                PKR
              </div>
              <div>
                <p className="text-[10px] uppercase font-bold text-slate-400 tracking-wider">Available Balance</p>
                <CurrencyDisplay amountMinor={activeWallet?.balance || 0} className="text-base font-bold text-slate-900" />
              </div>
            </div>
          </div>

          {/* Category Tabs */}
          <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
            {CATEGORIES.map((cat) => {
              const Icon = cat.icon;
              const active = category === cat.id;
              return (
                <button
                  key={cat.id}
                  type="button"
                  onClick={() => handleCategoryChange(cat.id)}
                  className={`flex items-center gap-3 p-3.5 rounded-2xl border text-left transition-all cursor-pointer ${
                    active
                      ? 'bg-emerald-600 text-white border-emerald-600 shadow-md shadow-emerald-600/15'
                      : 'bg-white text-slate-700 border-slate-200 hover:border-slate-300 hover:bg-slate-50'
                  }`}
                >
                  <div
                    className={`w-9 h-9 rounded-xl flex items-center justify-center shrink-0 ${
                      active ? 'bg-white/20 text-white' : cat.color
                    }`}
                  >
                    <Icon className="w-4 h-4" />
                  </div>
                  <div className="min-w-0">
                    <p className="text-sm font-semibold truncate">{cat.label}</p>
                    <p className={`text-[11px] truncate ${active ? 'text-emerald-100' : 'text-slate-400'}`}>
                      {cat.biller}
                    </p>
                  </div>
                </button>
              );
            })}
          </div>

          {/* Consumer Lookup Card */}
          <Card className="border-slate-200 shadow-sm">
            <CardHeader>
              <div className="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">
                <div>
                  <CardTitle className="text-base">Bill Inquiry — {currentCatMeta.biller}</CardTitle>
                  <CardDescription>
                    Enter your consumer number (e.g. <span className="font-mono font-semibold">{currentCatMeta.sample}</span>) to fetch the live bill statement
                  </CardDescription>
                </div>

                {/* Subtle Sandbox Demo Bills Reference Drawer Toggle */}
                <button
                  type="button"
                  onClick={() => setDrawerOpen((o) => !o)}
                  className="inline-flex items-center gap-1.5 text-xs font-semibold text-emerald-700 hover:text-emerald-800 bg-emerald-50 hover:bg-emerald-100/80 border border-emerald-200/80 px-3 py-1.5 rounded-xl transition-colors cursor-pointer self-start sm:self-auto"
                >
                  <BookOpen className="w-3.5 h-3.5" />
                  <span>Sandbox Demo Bills</span>
                  {drawerOpen ? <ChevronUp className="w-3.5 h-3.5" /> : <ChevronDown className="w-3.5 h-3.5" />}
                </button>
              </div>
            </CardHeader>
            <CardContent className="space-y-4">
              {/* Collapsible Reference Drawer */}
              {drawerOpen && (
                <div className="p-4 rounded-2xl bg-slate-50 border border-slate-200/90 space-y-3">
                  <div className="flex items-center justify-between">
                    <p className="text-xs font-bold uppercase tracking-wider text-slate-600">
                      Seeded Sandbox Bills (Click to Autofill)
                    </p>
                    <span className="text-[11px] text-slate-400">
                      {demoBillsData?.bills?.length ?? 0} bills available
                    </span>
                  </div>
                  <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
                    {(demoBillsData?.bills || []).map((bill) => (
                      <button
                        key={bill.id}
                        type="button"
                        onClick={() => handleDemoSelect(bill)}
                        className="flex items-center justify-between p-2.5 rounded-xl bg-white border border-slate-200 hover:border-emerald-400 hover:bg-emerald-50/40 transition-all text-left cursor-pointer"
                      >
                        <div>
                          <p className="text-xs font-mono font-bold text-slate-900">{bill.consumer_number}</p>
                          <p className="text-[11px] text-slate-500">
                            {bill.biller_name} • {bill.billing_month}
                          </p>
                        </div>
                        <div className="text-right">
                          <p className="text-xs font-mono font-semibold text-slate-800">
                            PKR {bill.formatted_amount}
                          </p>
                          <Badge variant={bill.status === 'paid' ? 'success' : 'warning'} className="text-[10px]">
                            {bill.status}
                          </Badge>
                        </div>
                      </button>
                    ))}
                  </div>
                </div>
              )}

              {/* Search Form */}
              <form onSubmit={handleLookup} className="flex flex-col sm:flex-row gap-3">
                <div className="flex-1">
                  <Input
                    placeholder={`Enter consumer number (e.g. ${currentCatMeta.sample})`}
                    value={consumerNumber}
                    onChange={(e) => setConsumerNumber(e.target.value)}
                    leftIcon={<Search className="w-4 h-4 text-slate-400" />}
                    required
                  />
                </div>
                <Button type="submit" isLoading={isLookingUp} className="sm:w-44">
                  Fetch Bill
                </Button>
              </form>

              {lookupError && (
                <div className="p-3.5 rounded-xl bg-rose-50 border border-rose-200 text-xs text-rose-800 flex items-center gap-2">
                  <XCircle className="w-4 h-4 text-rose-600 shrink-0" />
                  <span>{lookupError}</span>
                </div>
              )}
            </CardContent>
          </Card>

          {/* Paid Receipt State */}
          {paidReceipt && (
            <Card className="border-emerald-200 bg-emerald-50/50 shadow-sm">
              <CardContent className="p-6 space-y-4">
                <div className="flex items-start justify-between gap-4">
                  <div className="flex items-center gap-3">
                    <div className="w-11 h-11 rounded-2xl bg-emerald-600 text-white flex items-center justify-center shadow-sm">
                      <CheckCircle2 className="w-6 h-6" />
                    </div>
                    <div>
                      <h3 className="text-base font-bold text-emerald-950">Payment Receipt Confirmed</h3>
                      <p className="text-xs text-emerald-700">
                        {paidReceipt.bill.biller_name} ({paidReceipt.bill.consumer_number}) has been settled atomically.
                      </p>
                    </div>
                  </div>
                  <Badge variant="success">PAID</Badge>
                </div>

                <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 bg-white p-4 rounded-xl border border-emerald-200/70 text-xs">
                  <div>
                    <p className="text-slate-400 uppercase text-[10px] font-bold">Amount Paid</p>
                    <p className="font-mono font-bold text-slate-900 mt-0.5">
                      PKR {paidReceipt.bill.formatted_amount}
                    </p>
                  </div>
                  <div>
                    <p className="text-slate-400 uppercase text-[10px] font-bold">Billing Month</p>
                    <p className="font-semibold text-slate-800 mt-0.5">{paidReceipt.bill.billing_month}</p>
                  </div>
                  <div>
                    <p className="text-slate-400 uppercase text-[10px] font-bold">Reference ID</p>
                    <p className="font-mono text-slate-700 truncate mt-0.5" title={paidReceipt.transaction.reference_id}>
                      {paidReceipt.transaction.reference_id.slice(0, 12)}…
                    </p>
                  </div>
                  <div>
                    <p className="text-slate-400 uppercase text-[10px] font-bold">Paid At</p>
                    <p className="font-semibold text-slate-800 mt-0.5">
                      {paidReceipt.bill.paid_at ? new Date(paidReceipt.bill.paid_at).toLocaleString() : 'Just now'}
                    </p>
                  </div>
                </div>
              </CardContent>
            </Card>
          )}

          {/* Bill Details & MPIN Confirmation Card */}
          {selectedBill && !paidReceipt && (
            <Card className="border-slate-200 shadow-sm">
              <CardHeader className="border-b border-slate-100">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-3">
                    <div className="w-10 h-10 rounded-xl bg-slate-100 text-slate-700 flex items-center justify-center">
                      <Receipt className="w-5 h-5" />
                    </div>
                    <div>
                      <CardTitle className="text-base">{selectedBill.biller_name}</CardTitle>
                      <CardDescription className="font-mono text-xs">
                        Consumer #: {selectedBill.consumer_number} • Month: {selectedBill.billing_month}
                      </CardDescription>
                    </div>
                  </div>
                  <Badge variant={selectedBill.status === 'paid' ? 'success' : 'warning'}>
                    {selectedBill.status.toUpperCase()}
                  </Badge>
                </div>
              </CardHeader>

              <CardContent className="p-6 space-y-6">
                <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 p-4 rounded-2xl bg-slate-50 border border-slate-200/70">
                  <div>
                    <p className="text-[11px] font-semibold uppercase tracking-wider text-slate-400">
                      Bill Amount
                    </p>
                    <CurrencyDisplay
                      amountMinor={selectedBill.amount}
                      className="text-xl font-bold text-slate-900 mt-0.5"
                    />
                  </div>
                  <div>
                    <p className="text-[11px] font-semibold uppercase tracking-wider text-slate-400">
                      Due Date
                    </p>
                    <p className="text-sm font-semibold text-slate-800 mt-1 flex items-center gap-1.5">
                      <Calendar className="w-4 h-4 text-slate-400" />
                      {selectedBill.due_date}
                    </p>
                  </div>
                  <div>
                    <p className="text-[11px] font-semibold uppercase tracking-wider text-slate-400">
                      Platform Fee
                    </p>
                    <p className="text-sm font-semibold text-emerald-700 mt-1">PKR 0.00 (Free)</p>
                  </div>
                </div>

                {selectedBill.status === 'paid' ? (
                  <div className="p-4 rounded-xl bg-emerald-50 border border-emerald-200 text-emerald-900 text-xs flex items-center gap-2.5">
                    <CheckCircle2 className="w-4 h-4 text-emerald-600 shrink-0" />
                    <span>
                      This utility bill has already been paid on{' '}
                      <strong>
                        {selectedBill.paid_at ? new Date(selectedBill.paid_at).toLocaleString() : 'record'}
                      </strong>
                      . Duplicate payments are automatically prevented.
                    </span>
                  </div>
                ) : (
                  <form onSubmit={handlePayBill} className="space-y-4">
                    <div className="max-w-xs">
                      <Input
                        label="Confirm with 4-Digit MPIN"
                        type="password"
                        inputMode="numeric"
                        maxLength={4}
                        placeholder="••••"
                        value={mpin}
                        onChange={(e) => setMpin(e.target.value.replace(/\D/g, '').slice(0, 4))}
                        leftIcon={<Lock className="w-4 h-4 text-slate-400" />}
                        required
                      />
                    </div>

                    {payError && (
                      <div className="p-3.5 rounded-xl bg-rose-50 border border-rose-200 text-xs text-rose-800 flex items-center gap-2">
                        <XCircle className="w-4 h-4 text-rose-600 shrink-0" />
                        <span>{payError}</span>
                      </div>
                    )}

                    <div className="flex items-center justify-between pt-2">
                      <div className="flex items-center gap-1.5 text-xs text-slate-500">
                        <ShieldCheck className="w-4 h-4 text-emerald-600" />
                        <span>Protected by idempotency & atomic row locking</span>
                      </div>
                      <Button type="submit" isLoading={isPaying} size="lg">
                        Pay PKR {selectedBill.formatted_amount}
                      </Button>
                    </div>
                  </form>
                )}
              </CardContent>
            </Card>
          )}
        </div>
      </AppShell>
    </AuthGuard>
  );
}
