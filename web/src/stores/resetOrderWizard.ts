import { useOrderBillingStore } from './useOrderBillingStore'
import { useOrderConsultationStore } from './useOrderConsultationStore'
import { useOrderItemsStore } from './useOrderItemsStore'
import { useOrderStore } from './useOrderStore'

/**
 * Reset every wizard store to a fresh "New order" state.
 *
 * Single reset path shared by the orders list's "New order" button
 * (App) and the summary step's "Start another". Previously only the
 * summary reset, so reopening the wizard after exiting mid-flow
 * restored the previous session's step, draft, and form state.
 *
 * Lives in its own module (not orderUtils) to avoid an import cycle:
 * the step stores import orderUtils, never the reverse.
 */
export function resetOrderWizard(): void {
  useOrderStore.getState().reset()
  useOrderConsultationStore.getState().reset()
  useOrderItemsStore.getState().reset()
  useOrderBillingStore.getState().reset()
}
