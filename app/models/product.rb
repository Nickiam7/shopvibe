class Product < ApplicationRecord
  extend FriendlyId
  friendly_id :name, use: :slugged

  has_many :variants, dependent: :destroy
  has_many :product_images, -> { order(position: :asc) }, dependent: :destroy

  enum :status, { draft: 0, published: 1, archived: 2 }, default: :draft

  monetize :price_cents

  validates :name, presence: true, length: { maximum: 200 }
  validates :price_cents, numericality: { greater_than_or_equal_to: 0 }
  validates :currency, presence: true, length: { is: 3 }

  scope :listable, -> { published }
end
