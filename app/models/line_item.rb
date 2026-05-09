class LineItem < ApplicationRecord
  belongs_to :cart, optional: true
  belongs_to :order, optional: true
  belongs_to :variant

  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :unit_price_cents, numericality: { greater_than_or_equal_to: 0 }
  validate  :belongs_to_cart_or_order

  monetize :unit_price_cents

  def line_total_cents
    quantity * unit_price_cents
  end

  private

  def belongs_to_cart_or_order
    return if cart_id.present? ^ order_id.present?
    errors.add(:base, "Line item must belong to exactly one of cart or order")
  end
end
