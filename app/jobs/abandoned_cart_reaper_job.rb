class AbandonedCartReaperJob < ApplicationJob
  queue_as :default

  def perform
    Cart.abandoned.find_each do |cart|
      cart.line_items.destroy_all
      cart.destroy
    end
  end
end
