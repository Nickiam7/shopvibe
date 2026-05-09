module Stripe
  class CheckoutService
    def initialize(order)
      @order = order
    end

    def call
      ::Stripe::PaymentIntent.create(
        amount: @order.total_cents,
        currency: @order.currency.downcase,
        metadata: { order_id: @order.id },
        idempotency_key: idempotency_key
      )
    end

    private

    def idempotency_key
      "order_#{@order.id}_v#{@order.lock_version || 0}"
    end
  end
end
