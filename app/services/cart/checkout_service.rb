module Cart
  class CheckoutService
    def initialize(cart:, user:, shipping_address:)
      @cart = cart
      @user = user
      @shipping_address = shipping_address
    end

    def call
      ActiveRecord::Base.transaction do
        order = build_order
        Inventory::ReservationService.new(order: order).reserve!
        order.save!
        order
      end
    end

    private

    def build_order
      subtotal = @cart.subtotal_cents
      tax = (subtotal * 0.07).round
      shipping = subtotal.zero? ? 0 : 500

      order = @user.orders.build(
        status: :pending,
        currency: "USD",
        subtotal_cents: subtotal,
        tax_cents: tax,
        shipping_cents: shipping,
        total_cents: subtotal + tax + shipping,
        shipping_address: @shipping_address.to_h
      )

      @cart.line_items.each do |item|
        order.line_items.build(
          variant_id: item.variant_id,
          quantity: item.quantity,
          unit_price_cents: item.unit_price_cents
        )
      end

      order
    end
  end
end
