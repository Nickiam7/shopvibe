class Address < ApplicationRecord
  belongs_to :user

  enum :kind, { shipping: 0, billing: 1 }, default: :shipping

  validates :street1, :city, :postal_code, :country, presence: true
  validates :country, length: { is: 2 }

  def to_h
    attributes.slice("street1", "street2", "city", "state", "postal_code", "country")
  end
end
