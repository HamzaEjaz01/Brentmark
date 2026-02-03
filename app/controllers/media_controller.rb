# frozen_string_literal: true

class MediaController < ApplicationController
  layout 'dashboard'
  
  before_action :authenticate_user!
  before_action :load_filters
  before_action :search_products
  before_action :reload_cart!

  def index
    @products = @products.page(params[:page]).per(Product::PER_PAGE_ON_SHOP)
                .latest(column: :position, sort: :asc)
  end

  private

  def search_products
    @products = Searchable.call(
      klass_relation: base_relation,
      search_term: params[:term],
      filter: filter,
      sort: { column: sort_column, sort: sort_direction }
    )
  end

  def base_relation
    Product.media.active.publish.includes(:user_product_versions, media: [:media_categories, :products])
  end

  def filter
    params.fetch(:filter, {}).permit(Media.filter_fields).to_h.delete_if { |_, value| value.blank? }
  end

  def load_filters
    @media_categories = MediaCategory.active.pluck(:id, :name)
    @media_associated_products = Product.media_associated_products.pluck(:id, :title)
  end

  def sort_column
    case params.dig(:sort, :mode)
    when 'price_asc', 'price_desc'
      'renewal_price'
    when 'title_asc', 'title_desc'
      'title'
    else
      'created_at'
    end
  end

  def sort_direction
    case params.dig(:sort, :mode)
    when 'price_desc', 'title_desc'
      'desc'
    when 'price_asc', 'title_asc'
      'asc'
    else
      'desc'
    end
  end
end
