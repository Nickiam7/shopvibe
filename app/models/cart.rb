class Cart < ApplicationRecord
  belongs_to :user, optional: true
  has_many :line_items, dependent: :destroy
  has_many :variants, through: :line_items

  before_validation :assign_session_token, on: :create
  before_validation :assign_expiry, on: :create

  validates :session_token, presence: true, uniqueness: true

  scope :active,    -> { where("expires_at > ?", Time.current) }
  scope :abandoned, -> { where("expires_at <= ?", Time.current) }

  def subtotal_cents
    line_items.sum("quantity * unit_price_cents")
  end

  def empty?
    line_items.none?
  end

  private

  def assign_session_token
    self.session_token ||= SecureRandom.urlsafe_base64(32)
  end

  def assign_expiry
    self.expires_at ||= 14.days.from_now
  end
end
