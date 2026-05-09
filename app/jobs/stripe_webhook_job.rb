class StripeWebhookJob < ApplicationJob
  queue_as :default

  def perform(event_payload)
    Stripe::WebhookProcessor.new(event_payload).call
  end
end
