import { baseApi } from './baseApi';
import { MoneyRequestItem, MoneyRequestsResponse, Transaction, Wallet } from '@/src/types';

export const moneyRequestsApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    getMoneyRequests: builder.query<MoneyRequestsResponse, void>({
      query: () => ({
        url: '/money-requests',
        method: 'GET',
      }),
      providesTags: ['MoneyRequests'],
    }),

    createMoneyRequest: builder.mutation<
      { message: string; money_request: MoneyRequestItem },
      { payer_email: string; amount: number; note?: string }
    >({
      query: (body) => ({
        url: '/money-requests',
        method: 'POST',
        body,
      }),
      invalidatesTags: ['MoneyRequests'],
    }),

    acceptMoneyRequest: builder.mutation<
      { message: string; money_request: MoneyRequestItem; transaction: Transaction; wallet: Wallet },
      { id: number; mpin: string; idempotencyKey: string }
    >({
      query: ({ id, mpin, idempotencyKey }) => ({
        url: `/money-requests/${id}/accept`,
        method: 'POST',
        body: { mpin },
        headers: {
          'Idempotency-Key': idempotencyKey,
        },
      }),
      invalidatesTags: ['MoneyRequests', 'Transactions', 'Wallet', 'Profile', 'Reconciliation'],
    }),

    rejectMoneyRequest: builder.mutation<{ message: string; money_request: MoneyRequestItem }, number>({
      query: (id) => ({
        url: `/money-requests/${id}/reject`,
        method: 'POST',
      }),
      invalidatesTags: ['MoneyRequests'],
    }),

    cancelMoneyRequest: builder.mutation<{ message: string; money_request: MoneyRequestItem }, number>({
      query: (id) => ({
        url: `/money-requests/${id}/cancel`,
        method: 'POST',
      }),
      invalidatesTags: ['MoneyRequests'],
    }),
  }),
});

export const {
  useGetMoneyRequestsQuery,
  useCreateMoneyRequestMutation,
  useAcceptMoneyRequestMutation,
  useRejectMoneyRequestMutation,
  useCancelMoneyRequestMutation,
} = moneyRequestsApi;
