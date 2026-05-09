class WebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token

  def stripe
    payload   = request.body.read
    signature = request.env["HTTP_STRIPE_SIGNATURE"]
    secret    = Rails.application.credentials.dig(:stripe, :webhook_secret)

    event = ::Stripe::Webhook.construct_event(payload, signature, secret)
    StripeWebhookJob.perform_later(event.to_hash)
    head :ok
  rescue JSON::ParserError, ::Stripe::SignatureVerificationError
    head :bad_request
  end
end
