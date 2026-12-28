import { beforeEach, describe, expect, it } from 'vitest'

import { resetOrderWizard } from './resetOrderWizard'
import { useOrderBillingStore } from './useOrderBillingStore'
import { useOrderConsultationStore } from './useOrderConsultationStore'
import { useOrderItemsStore } from './useOrderItemsStore'
import { useOrderStore } from './useOrderStore'

// Regression test for the "new-order reset" annoyance: reopening the
// wizard from the orders list must start fresh, not restore the previous
// session's step, draft, and form state.

describe('resetOrderWizard', () => {
  beforeEach(() => {
    resetOrderWizard()
  })

  it('returns every wizard store to a fresh new-order state', () => {
    // Dirty every store the way a mid-flow session would.
    useOrderStore.setState({
      currentStep: 4,
      customerId: 'c1',
      orderSeq: '9',
      lastAutoSeq: '9',
      notes: 'urgent ring',
    })
    useOrderConsultationStore.setState({ walkIn: true, consultantId: 'k1' })
    useOrderBillingStore.setState({ discount: '10', paymentMethod: 'cash' })
    useOrderItemsStore.setState({ error: 'boom', submitting: true })

    resetOrderWizard()

    const shell = useOrderStore.getState()
    expect(shell.currentStep).toBe(1)
    expect(shell.order).toBeNull()
    expect(shell.customerId).toBe('')
    expect(shell.orderSeq).toBe('')
    expect(shell.lastAutoSeq).toBe('')
    expect(shell.notes).toBe('')
    expect(shell.error).toBeNull()

    const consultation = useOrderConsultationStore.getState()
    expect(consultation.walkIn).toBe(false)
    expect(consultation.consultantId).toBe('')

    const billing = useOrderBillingStore.getState()
    expect(billing.discount).toBe('')
    expect(billing.paymentMethod).toBe('')

    const items = useOrderItemsStore.getState()
    expect(items.error).toBeNull()
    expect(items.submitting).toBe(false)
  })
})
