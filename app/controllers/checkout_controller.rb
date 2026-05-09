class CheckoutController < ApplicationController
  before_action :authenticate_user!
  before_action :load_cart

  def new
    redirect_to cart_path, alert: "Your cart is empty." if @cart.empty?
  end

  def create
    address = current_user.default_address || current_user.addresses.shipping.first
    return redirect_to new_address_path, alert: "Add a shipping address first." unless address

    order = ::Cart::CheckoutService.new(cart: @cart, user: current_user, shipping_address: address).call
    intent = order.process_stripe_charge

    redirect_to order_path(order), notice: "Payment intent #{intent.id} created."
  rescue ::Inventory::ReservationService::InventoryError => e
    redirect_to cart_path, alert: e.message
  end

  private

  def load_cart
    @cart = Cart.find_by(session_token: session[:cart_token])
    redirect_to cart_path, alert: "Your cart is empty." unless @cart
  end
end
