'use client';

import React, { Suspense } from 'react';
import Link from 'next/link';
import { usePathname, useSearchParams } from 'next/navigation';
import { useAppDispatch, useAppSelector } from '@/src/redux/hooks';
import { logout } from '@/src/redux/slices/authSlice';
import { baseApi } from '@/src/redux/api/baseApi';
import { useLogoutMutation } from '@/src/redux/api/authApi';
import { useGetMoneyRequestsQuery } from '@/src/redux/api/moneyRequestsApi';
import { useGetRiskAlertsQuery } from '@/src/redux/api/adminApi';
import {
  LayoutDashboard,
  Send,
  ArrowDownToLine,
  Receipt,
  HandCoins,
  User,
  History,
  ShieldCheck,
  LogOut,
  Wallet as WalletIcon,
  Scale,
  Users,
  AlertTriangle,
  Settings,
} from 'lucide-react';
import { cn } from '@/src/lib/utils';
import { toast } from 'sonner';

export interface AppShellProps {
  children: React.ReactNode;
}

interface NavItem {
  label: string;
  href: string;
  tab?: string;
  icon: React.ComponentType<{ className?: string }>;
}

const USER_NAV_ITEMS: NavItem[] = [
  { label: 'Dashboard', href: '/dashboard', icon: LayoutDashboard },
  { label: 'Send Money', href: '/send', icon: Send },
  { label: 'Add Money', href: '/deposit', icon: ArrowDownToLine },
  { label: 'Transactions', href: '/transactions', icon: History },
  { label: 'Pay Bills', href: '/bills', icon: Receipt },
  { label: 'Requests', href: '/requests', icon: HandCoins },
  { label: 'Profile', href: '/profile', icon: User },
];

const ADMIN_NAV_ITEMS: NavItem[] = [
  { label: 'Reconciliation & Overview', href: '/admin?tab=reconciliation', tab: 'reconciliation', icon: Scale },
  { label: 'Users & Wallets', href: '/admin?tab=users', tab: 'users', icon: Users },
  { label: 'Transactions & Reversals', href: '/admin?tab=transactions', tab: 'transactions', icon: History },
  { label: 'Risk Alerts', href: '/admin?tab=risk', tab: 'risk', icon: AlertTriangle },
  { label: 'System Limits & Audit Logs', href: '/admin?tab=settings', tab: 'settings', icon: Settings },
  { label: 'Admin Profile', href: '/profile', icon: User },
];

const USER_MOBILE_NAV_ITEMS: NavItem[] = [
  { label: 'Dashboard', href: '/dashboard', icon: LayoutDashboard },
  { label: 'Send', href: '/send', icon: Send },
  { label: 'Bills', href: '/bills', icon: Receipt },
  { label: 'Requests', href: '/requests', icon: HandCoins },
  { label: 'Profile', href: '/profile', icon: User },
];

const ADMIN_MOBILE_NAV_ITEMS: NavItem[] = [
  { label: 'Overview', href: '/admin?tab=reconciliation', tab: 'reconciliation', icon: Scale },
  { label: 'Users', href: '/admin?tab=users', tab: 'users', icon: Users },
  { label: 'Txns', href: '/admin?tab=transactions', tab: 'transactions', icon: History },
  { label: 'Alerts', href: '/admin?tab=risk', tab: 'risk', icon: AlertTriangle },
  { label: 'Limits', href: '/admin?tab=settings', tab: 'settings', icon: Settings },
];

function isNavItemActive(item: NavItem, pathname: string, activeAdminTab: string): boolean {
  if (item.tab) {
    return pathname === '/admin' && activeAdminTab === item.tab;
  }
  return pathname === item.href;
}

function DesktopNavList({
  pathname,
  isAdmin,
  navItems,
  pendingRequestsCount,
  riskAlertsCount,
  activeAdminTab,
}: {
  pathname: string;
  isAdmin: boolean;
  navItems: NavItem[];
  pendingRequestsCount: number;
  riskAlertsCount: number;
  activeAdminTab: string;
}) {
  return (
    <nav className="flex-1 px-4 py-6 space-y-1.5 overflow-y-auto">
      {navItems.map((item) => {
        const Icon = item.icon;
        const isActive = isNavItemActive(item, pathname, activeAdminTab);
        const badgeCount =
          item.href === '/requests'
            ? pendingRequestsCount
            : item.tab === 'risk'
            ? riskAlertsCount
            : 0;

        return (
          <Link
            key={item.href}
            href={item.href}
            className={cn(
              'flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-medium transition-all duration-150',
              isActive
                ? isAdmin
                  ? 'bg-rose-50 text-rose-700 font-semibold shadow-xs'
                  : 'bg-emerald-50 text-emerald-700 font-semibold shadow-xs'
                : 'text-slate-600 hover:text-slate-900 hover:bg-slate-100/70'
            )}
          >
            <Icon
              className={cn(
                'w-4 h-4 shrink-0 transition-colors',
                isActive
                  ? isAdmin
                    ? 'text-rose-600'
                    : 'text-emerald-600'
                  : 'text-slate-400 group-hover:text-slate-600'
              )}
            />
            <span className="flex-1 truncate">{item.label}</span>
            {badgeCount > 0 && (
              <span
                className={cn(
                  'ml-auto inline-flex items-center justify-center min-w-[20px] h-5 px-1.5 text-[10px] font-bold rounded-full shadow-xs',
                  item.tab === 'risk'
                    ? isActive
                      ? 'bg-rose-600 text-white'
                      : 'bg-amber-100 text-amber-800'
                    : 'bg-rose-600 text-white'
                )}
              >
                {badgeCount > 99 ? '99+' : badgeCount}
              </span>
            )}
          </Link>
        );
      })}
    </nav>
  );
}

function DesktopNavWithSearchParams(props: {
  pathname: string;
  isAdmin: boolean;
  navItems: NavItem[];
  pendingRequestsCount: number;
  riskAlertsCount: number;
}) {
  const searchParams = useSearchParams();
  const activeAdminTab = searchParams.get('tab') || 'reconciliation';
  return <DesktopNavList {...props} activeAdminTab={activeAdminTab} />;
}

function MobileBottomNavList({
  pathname,
  isAdmin,
  mobileNavItems,
  pendingRequestsCount,
  riskAlertsCount,
  activeAdminTab,
}: {
  pathname: string;
  isAdmin: boolean;
  mobileNavItems: NavItem[];
  pendingRequestsCount: number;
  riskAlertsCount: number;
  activeAdminTab: string;
}) {
  return (
    <div className="grid grid-cols-5 h-16">
      {mobileNavItems.map((item) => {
        const Icon = item.icon;
        const isActive = isNavItemActive(item, pathname, activeAdminTab);
        const badgeCount =
          item.href === '/requests'
            ? pendingRequestsCount
            : item.tab === 'risk'
            ? riskAlertsCount
            : 0;

        return (
          <Link
            key={item.href}
            href={item.href}
            className={cn(
              'flex flex-col items-center justify-center min-h-[48px] py-1 transition-colors select-none',
              isActive
                ? isAdmin
                  ? 'text-rose-600 font-semibold'
                  : 'text-emerald-600 font-semibold'
                : 'text-slate-500 hover:text-slate-800'
            )}
          >
            <div className="relative">
              <Icon
                className={cn(
                  'w-5 h-5 mb-0.5',
                  isActive && (isAdmin ? 'text-rose-600' : 'text-emerald-600')
                )}
              />
              {badgeCount > 0 && (
                <span className="absolute -top-1 -right-2 inline-flex items-center justify-center min-w-[16px] h-4 px-1 text-[9px] font-bold rounded-full bg-rose-600 text-white">
                  {badgeCount > 9 ? '9+' : badgeCount}
                </span>
              )}
            </div>
            <span className="text-[10px] tracking-tight">{item.label}</span>
          </Link>
        );
      })}
    </div>
  );
}

function MobileBottomNavWithSearchParams(props: {
  pathname: string;
  isAdmin: boolean;
  mobileNavItems: NavItem[];
  pendingRequestsCount: number;
  riskAlertsCount: number;
}) {
  const searchParams = useSearchParams();
  const activeAdminTab = searchParams.get('tab') || 'reconciliation';
  return <MobileBottomNavList {...props} activeAdminTab={activeAdminTab} />;
}

export function AppShell({ children }: AppShellProps) {
  const pathname = usePathname();
  const dispatch = useAppDispatch();
  const { user, token } = useAppSelector((state) => state.auth);
  const [logoutApi] = useLogoutMutation();

  const isAdmin = user?.role === 'admin';

  const { data: requestsData } = useGetMoneyRequestsQuery(undefined, {
    skip: !token || isAdmin,
    pollingInterval: 30000,
  });
  const pendingRequestsCount = requestsData?.pending_incoming_count ?? 0;

  const { data: riskAlertsData } = useGetRiskAlertsQuery(
    { page: 1 },
    {
      skip: !token || !isAdmin,
      pollingInterval: 30000,
    }
  );
  const riskAlertsCount = riskAlertsData?.pagination?.total ?? 0;

  const handleLogout = async () => {
    try {
      await logoutApi().unwrap();
    } catch {
      // ignore network errors on logout
    } finally {
      dispatch(logout());
      dispatch(baseApi.util.resetApiState());
      toast.success('Logged out successfully');
      window.location.href = '/login';
    }
  };

  const navItems = isAdmin ? ADMIN_NAV_ITEMS : USER_NAV_ITEMS;
  const mobileNavItems = isAdmin ? ADMIN_MOBILE_NAV_ITEMS : USER_MOBILE_NAV_ITEMS;

  return (
    <div className="min-h-screen bg-slate-50 flex flex-col md:flex-row text-slate-900">
      {/* Desktop Fixed Left Sidebar */}
      <aside className="hidden md:flex flex-col w-64 fixed inset-y-0 left-0 bg-white border-r border-slate-200/80 z-30 shadow-xs">
        {/* Brand Header */}
        <div className="p-6 border-b border-slate-100 flex items-center gap-3">
          <div
            className={cn(
              'w-10 h-10 rounded-xl flex items-center justify-center text-white shadow-md',
              isAdmin
                ? 'bg-gradient-to-tr from-rose-600 to-indigo-600 shadow-rose-500/20'
                : 'bg-gradient-to-tr from-emerald-600 to-teal-500 shadow-emerald-500/20'
            )}
          >
            {isAdmin ? <ShieldCheck className="w-5 h-5" /> : <WalletIcon className="w-5 h-5" />}
          </div>
          <div>
            <div className="flex items-center gap-1.5">
              <span className="font-bold text-lg text-slate-900 tracking-tight">PayPen</span>
              <span
                className={cn(
                  'text-[10px] font-semibold tracking-wider uppercase px-1.5 py-0.5 rounded-sm',
                  isAdmin
                    ? 'bg-rose-100 text-rose-800 border border-rose-200'
                    : 'bg-emerald-100 text-emerald-800'
                )}
              >
                {isAdmin ? 'Admin' : 'Fintech'}
              </span>
            </div>
            <p className="text-xs text-slate-500">
              {isAdmin ? 'System Administration' : 'Digital Wallet & Ledger'}
            </p>
          </div>
        </div>

        {/* Navigation Items */}
        <Suspense
          fallback={
            <DesktopNavList
              pathname={pathname}
              isAdmin={isAdmin}
              navItems={navItems}
              pendingRequestsCount={pendingRequestsCount}
              riskAlertsCount={riskAlertsCount}
              activeAdminTab="reconciliation"
            />
          }
        >
          <DesktopNavWithSearchParams
            pathname={pathname}
            isAdmin={isAdmin}
            navItems={navItems}
            pendingRequestsCount={pendingRequestsCount}
            riskAlertsCount={riskAlertsCount}
          />
        </Suspense>

        {/* User Footer Profile */}
        <div className="p-4 border-t border-slate-100 bg-slate-50/50">
          <div className="flex items-center justify-between">
            <Link
              href="/profile"
              className="flex items-center gap-3 min-w-0 hover:opacity-80 transition-opacity"
            >
              <div
                className={cn(
                  'w-9 h-9 rounded-full flex items-center justify-center font-bold text-sm shrink-0 border',
                  isAdmin
                    ? 'bg-rose-600/10 text-rose-700 border-rose-600/20'
                    : 'bg-emerald-600/10 text-emerald-700 border-emerald-600/20'
                )}
              >
                {user?.name ? user.name.slice(0, 2).toUpperCase() : 'PP'}
              </div>
              <div className="min-w-0">
                <p className="text-sm font-semibold text-slate-800 truncate">{user?.name || 'User'}</p>
                <p className="text-xs text-slate-400 truncate">
                  {isAdmin ? 'System Administrator' : user?.email}
                </p>
              </div>
            </Link>
            <button
              onClick={handleLogout}
              title="Log out"
              className="p-2 text-slate-400 hover:text-rose-600 hover:bg-rose-50 rounded-xl transition-colors cursor-pointer"
            >
              <LogOut className="w-4 h-4" />
            </button>
          </div>
        </div>
      </aside>

      {/* Mobile Top Sticky Bar */}
      <header className="md:hidden sticky top-0 z-40 bg-white/90 backdrop-blur-md border-b border-slate-200 px-4 h-14 flex items-center justify-between">
        <Link href={isAdmin ? '/admin' : '/dashboard'} className="flex items-center gap-2">
          <div
            className={cn(
              'w-7 h-7 rounded-lg flex items-center justify-center text-white font-bold text-xs shadow-xs',
              isAdmin ? 'bg-rose-600' : 'bg-emerald-600'
            )}
          >
            {isAdmin ? 'AD' : 'PP'}
          </div>
          <span className="font-bold text-base text-slate-900 tracking-tight">PayPen</span>
          {isAdmin && (
            <span className="text-[10px] font-semibold px-1.5 py-0.5 rounded-sm bg-rose-100 text-rose-800">
              Admin
            </span>
          )}
        </Link>
        <div className="flex items-center gap-2">
          <Link
            href="/profile"
            className={cn(
              'w-8 h-8 rounded-full flex items-center justify-center text-xs font-bold border',
              isAdmin
                ? 'bg-rose-600/10 text-rose-700 border-rose-600/20'
                : 'bg-emerald-600/10 text-emerald-700 border-emerald-600/20'
            )}
          >
            {user?.name ? user.name.slice(0, 2).toUpperCase() : 'PP'}
          </Link>
          <button
            onClick={handleLogout}
            className="p-1.5 text-slate-400 hover:text-rose-600 transition-colors"
          >
            <LogOut className="w-4 h-4" />
          </button>
        </div>
      </header>

      {/* Main Content Area */}
      <main className="flex-1 md:pl-64 flex flex-col min-h-screen pb-20 md:pb-8">
        <div className="p-4 sm:p-6 lg:p-8 max-w-7xl w-full mx-auto">{children}</div>
      </main>

      {/* Mobile Fixed Bottom Navigation Bar (375px friendly, zero overflow) */}
      <nav className="md:hidden fixed bottom-0 left-0 right-0 z-40 bg-white/95 backdrop-blur-md border-t border-slate-200 safe-area-bottom shadow-lg">
        <Suspense
          fallback={
            <MobileBottomNavList
              pathname={pathname}
              isAdmin={isAdmin}
              mobileNavItems={mobileNavItems}
              pendingRequestsCount={pendingRequestsCount}
              riskAlertsCount={riskAlertsCount}
              activeAdminTab="reconciliation"
            />
          }
        >
          <MobileBottomNavWithSearchParams
            pathname={pathname}
            isAdmin={isAdmin}
            mobileNavItems={mobileNavItems}
            pendingRequestsCount={pendingRequestsCount}
            riskAlertsCount={riskAlertsCount}
          />
        </Suspense>
      </nav>
    </div>
  );
}
