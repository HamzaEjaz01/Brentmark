# frozen_string_literal: true

module Bpanel
  class ProductVersionsController < BaseController
    before_action :set_product_version, only: %i[show]

    def index
      @products = Product.versioned_products
      @product_versions =
        Searchable.call(klass_relation: ProductVersion, filter: filter)
                  .includes(:product)
                  .page(params[:page])
                  .per(ProductVersion::PER_PAGE)
    end

    def show; end

    private

    def filter
      params.fetch(:filter, {}).permit(ProductVersion.filter_fields).to_h.delete_if { |_, value| value.blank? }
    end

    def set_product_version
      @product_version = ProductVersion.find(params[:id])
    end
  end
end
