class Order < ApplicationRecord
  belongs_to :user
  has_many :line_items, dependent: :destroy
  has_many :variants, through: :line_items

  enum :status, {
    pending:    0,
    paid:       1,
    fulfilled:  2,
    shipped:    3,
    delivered:  4,
    cancelled:  5,
    refunded:   6
  }, default: :pending

  monetize :subtotal_cents
  monetize :tax_cents
  monetize :shipping_cents
  monetize :total_cents

  validates :currency, presence: true, length: { is: 3 }
  validates :payment_intent_id, uniqueness: true, allow_nil: true

  scope :recent, -> { order(created_at: :desc) }
  scope :paid_or_later, -> { where(status: [ :paid, :fulfilled, :shipped, :delivered ]) }

  def process_stripe_charge
    Stripe::CheckoutService.new(self).call
  end

  def mark_paid!(payment_intent_id:)
    update!(status: :paid, payment_intent_id: payment_intent_id)
    Order::FulfillmentService.new(self).call
  end
end
