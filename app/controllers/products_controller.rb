# frozen_string_literal: true

class ProductsController < ApplicationController
  before_action :set_product, only: %i[show]

  def index
    product_service = ProductService.new
    @products = product_service.fetch_products(params, true_user, current_user)
    @categories = Category.active.where.not("LOWER(name) = ?", "membership").pluck(:id, :name, :slug)
  end

  def show
    @related_products = @product.related_category_products

    @related_products = @related_products.limit(4)
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end
end
