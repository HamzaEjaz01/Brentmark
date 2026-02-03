# frozen_string_literal: true

module Bpanel
  class ProductsController < BaseProductsController
    include ProductAttachmentRenameConcern

    before_action :set_categories, only: %i[new edit update create index]
    before_action :remove_version_attributes, only: %i[create update]

    def index
      @products = @products.page(params[:page]).per(Product::PER_PAGE)
      @statuses = Product::PRODUCT_STATUSES
    end

    def show
      @product_versions = @product.product_versions.includes(:product_version_attachments).latest
    end

    def new
      @product = Product.new
      @product_versions = @product.product_versions.build
      @content_types = @product.content_types.build
    end

    def edit
      @product_versions = @product.product_versions.includes(:product_version_attachments).latest if @product.desktop_app?
      @content_types = @product.ordered_content_types.presence || @product.content_types.build
    end

    def create
      process_attachments
      @product = Product.new(product_params)

      if @product.save
        create_quickbooks_accounts
        redirect_to bpanel_products_path, notice: 'Product successfully created.'
      else
        clear_flash
        render :new
      end
    end

    def update
      process_attachments

      if @product.update(product_params)
        create_or_update_quickbooks_item
        redirect_to bpanel_product_path(@product), notice: 'Product successfully updated.'
      else
        clear_flash
        render :edit
      end
    rescue StandardError => e
      redirect_to bpanel_products_path, alert: e.message
    end

    private

    def product_scope
      Product.not_media
    end

    def product_includes
      [:category]
    end

    def resource_name
      'Product'
    end

    def index_path
      %i[bpanel products]
    end

    def filter_fields
      Product.filter_fields
    end

    def set_categories
      @categories = Category.active.pluck(:name, :id)
    end

    def product_params
      process_prices

      attrs =
        [
          :title, :short_description, :renewal_price, :product_type, :status, :link,
          :category_id, :image_cache, :sales_price, :sale_start_date, :sale_end_date,
          :discount_price_quantity, :on_boarding_price, :acronym, :discount_price, :image,
          :on_boarding_expiry, :renewal_expiry, product_version_params,
          product_attachment_params, content_types_params
        ]
      params.require(:product).permit(attrs)
    end

    def product_version_params
      {
        product_versions_attributes: [
          :id, :name, :version, :_destroy,
          product_version_attachments_attributes: %i[
            id name attachment attachment_cache _destroy
          ]
        ]
      }
    end

    def product_attachment_params
      {
        product_attachment_attributes: %i[attachment attachment_cache id]
      }
    end

    def content_types_params
      {
        content_types_attributes: %i[id title content position _destroy]
      }
    end

    def remove_version_attributes
      return if product_params[:product_type] == 'desktop_app'

      params[:product].delete :product_versions_attributes
    end

    def clear_flash
      @product.errors.messages.delete(:"product_versions.product_version_attachments.attachment")
      @product.errors.messages.delete(:"product_attachment.attachment")
    end
  end
end
