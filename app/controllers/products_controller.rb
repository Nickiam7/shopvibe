class ProductsController < ApplicationController
  def index
    @products = Product.listable.includes(:product_images).page(params[:page])
  end

  def show
    @product = Product.listable.friendly.find(params[:id])
    @variants = @product.variants.where("inventory_on_hand > inventory_reserved")
  end
end
