import { baseApi } from './baseApi';
import {
  AdminUsersResponse,
  AuditLogsResponse,
  ReconciliationResponse,
  RiskAlertsResponse,
  SystemSettings,
  Transaction,
  TransactionsFilterParams,
  TransactionsResponse,
  Wallet,
} from '@/src/types';

export const adminApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    getReconciliation: builder.query<ReconciliationResponse, void>({
      query: () => ({
        url: '/admin/reconciliation',
        method: 'GET',
      }),
      providesTags: ['Reconciliation'],
    }),

    getAdminUsers: builder.query<
      AdminUsersResponse,
      { search?: string; status?: string; page?: number } | void
    >({
      query: (params) => {
        const qs = new URLSearchParams();
        if (params?.search) qs.set('search', params.search);
        if (params?.status && params.status !== 'all') qs.set('status', params.status);
        if (params?.page) qs.set('page', params.page.toString());
        const str = qs.toString();
        return {
          url: `/admin/users${str ? `?${str}` : ''}`,
          method: 'GET',
        };
      },
      providesTags: ['AdminUsers'],
    }),

    updateWalletStatus: builder.mutation<
      { message: string; wallet: Wallet },
      { walletId: number; status: 'active' | 'frozen'; reason: string }
    >({
      query: ({ walletId, status, reason }) => ({
        url: `/admin/wallets/${walletId}/status`,
        method: 'PATCH',
        body: { status, reason },
      }),
      invalidatesTags: ['AdminUsers', 'AuditLogs', 'Reconciliation'],
    }),

    getAdminTransactions: builder.query<TransactionsResponse, TransactionsFilterParams | void>({
      query: (params) => {
        const qs = new URLSearchParams();
        if (params?.search) qs.set('search', params.search);
        if (params?.type && params.type !== 'all') qs.set('type', params.type);
        if (params?.status && params.status !== 'all') qs.set('status', params.status);
        if (params?.page) qs.set('page', params.page.toString());
        const str = qs.toString();
        return {
          url: `/admin/transactions${str ? `?${str}` : ''}`,
          method: 'GET',
        };
      },
      providesTags: ['AdminTransactions'],
    }),

    reverseTransaction: builder.mutation<
      { message: string; original_transaction: Transaction; reversal_transaction: Transaction },
      { transactionId: number; reason: string }
    >({
      query: ({ transactionId, reason }) => ({
        url: `/admin/transactions/${transactionId}/reverse`,
        method: 'POST',
        body: { reason },
      }),
      invalidatesTags: ['AdminTransactions', 'RiskAlerts', 'AdminUsers', 'Reconciliation', 'AuditLogs'],
    }),

    getRiskAlerts: builder.query<RiskAlertsResponse, { page?: number } | void>({
      query: (params) => ({
        url: params?.page ? `/admin/risk-alerts?page=${params.page}` : '/admin/risk-alerts',
        method: 'GET',
      }),
      providesTags: ['RiskAlerts'],
    }),

    dismissRiskAlert: builder.mutation<
      { message: string; transaction: Transaction },
      { transactionId: number; reason?: string }
    >({
      query: ({ transactionId, reason }) => ({
        url: `/admin/risk-alerts/${transactionId}/dismiss`,
        method: 'POST',
        body: reason ? { reason } : {},
      }),
      invalidatesTags: ['RiskAlerts', 'AdminTransactions', 'AuditLogs'],
    }),

    getSystemSettings: builder.query<{ settings: SystemSettings }, void>({
      query: () => ({
        url: '/admin/settings',
        method: 'GET',
      }),
      providesTags: ['Settings'],
    }),

    updateSystemSettings: builder.mutation<
      { message: string; settings: SystemSettings },
      Partial<{
        fee_percentage: number;
        max_single_transfer_minor: number;
        daily_transfer_limit_minor: number;
        fraud_flag_threshold_minor: number;
        monthly_receive_limit_minor: number;
      }>
    >({
      query: (body) => ({
        url: '/admin/settings',
        method: 'PATCH',
        body,
      }),
      invalidatesTags: ['Settings', 'AuditLogs', 'Profile'],
    }),

    getAuditLogs: builder.query<AuditLogsResponse, { action?: string; page?: number } | void>({
      query: (params) => {
        const qs = new URLSearchParams();
        if (params?.action && params.action !== 'all') qs.set('action', params.action);
        if (params?.page) qs.set('page', params.page.toString());
        const str = qs.toString();
        return {
          url: `/admin/audit-logs${str ? `?${str}` : ''}`,
          method: 'GET',
        };
      },
      providesTags: ['AuditLogs'],
    }),
  }),
});

export const {
  useGetReconciliationQuery,
  useLazyGetReconciliationQuery,
  useGetAdminUsersQuery,
  useUpdateWalletStatusMutation,
  useGetAdminTransactionsQuery,
  useReverseTransactionMutation,
  useGetRiskAlertsQuery,
  useDismissRiskAlertMutation,
  useGetSystemSettingsQuery,
  useUpdateSystemSettingsMutation,
  useGetAuditLogsQuery,
} = adminApi;
