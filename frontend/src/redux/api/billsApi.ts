import { baseApi } from './baseApi';
import { BillCategory, Transaction, UtilityBill, Wallet } from '@/src/types';

export const billsApi = baseApi.injectEndpoints({
  endpoints: (builder) => ({
    getDemoBills: builder.query<{ bills: UtilityBill[] }, BillCategory | void>({
      query: (category) => ({
        url: category ? `/bills?category=${category}` : '/bills',
        method: 'GET',
      }),
      providesTags: ['Bills'],
    }),

    lookupBill: builder.query<{ bill: UtilityBill }, { category: BillCategory; consumer_number: string }>({
      query: ({ category, consumer_number }) => ({
        url: `/bills/lookup?category=${encodeURIComponent(category)}&consumer_number=${encodeURIComponent(consumer_number)}`,
        method: 'GET',
      }),
    }),

    payBill: builder.mutation<
      { message: string; bill: UtilityBill; transaction: Transaction; wallet: Wallet },
      { billId: number; mpin: string; idempotencyKey: string }
    >({
      query: ({ billId, mpin, idempotencyKey }) => ({
        url: `/bills/${billId}/pay`,
        method: 'POST',
        body: { mpin },
        headers: {
          'Idempotency-Key': idempotencyKey,
        },
      }),
      invalidatesTags: ['Bills', 'Transactions', 'Wallet', 'Profile', 'Reconciliation'],
    }),
  }),
});

export const {
  useGetDemoBillsQuery,
  useLazyLookupBillQuery,
  usePayBillMutation,
} = billsApi;
