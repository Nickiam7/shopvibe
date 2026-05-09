module Cart
  class AddItemService
    def initialize(cart:, variant:, quantity: 1)
      @cart = cart
      @variant = variant
      @quantity = quantity
    end

    def call
      ActiveRecord::Base.transaction do
        @variant.lock!
        existing = @cart.line_items.find_by(variant_id: @variant.id)
        if existing
          existing.update!(quantity: existing.quantity + @quantity)
          existing
        else
          @cart.line_items.create!(
            variant: @variant,
            quantity: @quantity,
            unit_price_cents: @variant.effective_price_cents
          )
        end
      end
    end
  end
end
