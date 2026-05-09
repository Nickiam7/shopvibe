class LineItemsController < ApplicationController
  before_action :load_cart

  def create
    variant = Variant.find(params[:variant_id])
    @line_item = Cart::AddItemService.new(
      cart: @cart,
      variant: variant,
      quantity: params.fetch(:quantity, 1).to_i
    ).call

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to cart_path }
    end
  end

  def update
    @line_item = @cart.line_items.find(params[:id])
    @line_item.update(line_item_params)
    redirect_to cart_path
  end

  def destroy
    @line_item = @cart.line_items.find(params[:id])
    @line_item.destroy
    redirect_to cart_path
  end

  private

  def load_cart
    @cart = Cart.find_or_create_by(session_token: session[:cart_token]) do |c|
      c.user = current_user if user_signed_in?
      session[:cart_token] = c.session_token
    end
  end

  def line_item_params
    params.require(:line_item).permit(:quantity)
  end
end
