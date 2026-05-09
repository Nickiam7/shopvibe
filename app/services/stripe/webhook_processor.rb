module Stripe
  class WebhookProcessor
    HANDLED_EVENTS = %w[
      checkout.session.completed
      payment_intent.succeeded
      payment_intent.payment_failed
      charge.refunded
    ].freeze

    def initialize(event_payload)
      @payload = event_payload
    end

    def call
      return unless HANDLED_EVENTS.include?(@payload["type"])

      WebhookEvent.find_or_create_by(event_id: @payload["id"]) do |we|
        we.event_type = @payload["type"]
        we.payload = @payload
      end.then do |we|
        return if we.processed?
        dispatch
        we.mark_processed!
      end
    end

    private

    def dispatch
      case @payload["type"]
      when "checkout.session.completed", "payment_intent.succeeded"
        handle_payment_success
      when "charge.refunded"
        handle_refund
      end
    end

    def handle_payment_success
      order_id = @payload.dig("data", "object", "metadata", "order_id")
      return unless order_id
      order = Order.find_by(id: order_id)
      order&.mark_paid!(payment_intent_id: @payload.dig("data", "object", "id"))
    end

    def handle_refund
      payment_intent_id = @payload.dig("data", "object", "payment_intent")
      Order.find_by(payment_intent_id: payment_intent_id)&.update(status: :refunded)
    end
  end
end
