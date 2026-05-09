class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :addresses, dependent: :destroy
  has_many :orders, dependent: :restrict_with_error
  has_many :carts, dependent: :destroy
  belongs_to :default_address, class_name: "Address", optional: true

  validates :full_name, length: { maximum: 100 }, allow_blank: true
end
