class CartsController < ApplicationController
  before_action :load_cart

  def show
  end

  def update
    @cart.update(cart_params)
    redirect_to cart_path
  end

  private

  def load_cart
    @cart = Cart.find_or_create_by(session_token: session[:cart_token]) do |c|
      c.user = current_user if user_signed_in?
      session[:cart_token] = c.session_token
    end
  end

  def cart_params
    params.require(:cart).permit(:expires_at)
  end
end
