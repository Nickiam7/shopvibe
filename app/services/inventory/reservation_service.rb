module Inventory
  class ReservationService
    InventoryError = Class.new(StandardError)

    def initialize(order:)
      @order = order
    end

    def reserve!
      ActiveRecord::Base.transaction do
        @order.line_items.each do |item|
          variant = Variant.lock.find(item.variant_id)
          raise InventoryError, "#{variant.sku} out of stock" if variant.available_quantity < item.quantity
          variant.update!(inventory_reserved: variant.inventory_reserved + item.quantity)
        end
      end
    end

    def release!
      ActiveRecord::Base.transaction do
        @order.line_items.each do |item|
          variant = Variant.lock.find(item.variant_id)
          variant.update!(inventory_reserved: [ variant.inventory_reserved - item.quantity, 0 ].max)
        end
      end
    end

    def commit!
      ActiveRecord::Base.transaction do
        @order.line_items.each do |item|
          variant = Variant.lock.find(item.variant_id)
          variant.update!(
            inventory_on_hand: variant.inventory_on_hand - item.quantity,
            inventory_reserved: variant.inventory_reserved - item.quantity
          )
        end
      end
    end
  end
end
