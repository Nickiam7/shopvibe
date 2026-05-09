class ProductImage < ApplicationRecord
  belongs_to :product
  has_one_attached :image

  validates :image, presence: true
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  default_scope -> { order(position: :asc) }
end
