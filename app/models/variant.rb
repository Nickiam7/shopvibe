class Variant < ApplicationRecord
  belongs_to :product
  has_many :line_items, dependent: :restrict_with_error

  validates :sku, presence: true, uniqueness: true
  validates :inventory_on_hand, :inventory_reserved,
            numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  monetize :price_cents_override, as: "price_override", allow_nil: true

  def available_quantity
    inventory_on_hand - inventory_reserved
  end

  def in_stock?
    available_quantity > 0
  end

  def effective_price_cents
    price_cents_override.presence || product.price_cents
  end
end
