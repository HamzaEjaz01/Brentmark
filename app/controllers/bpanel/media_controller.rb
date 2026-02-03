# frozen_string_literal: true

module Bpanel
  class MediaController < BaseProductsController
    before_action :set_media_categories, only: %i[index new edit update create]
    before_action :set_associated_products, only: %i[index new edit update create]

    def index
      @products = @products.page(params[:page]).per(Product::PER_PAGE)
    end

    def show; end

    def new
      @product = Product.new
      @product.build_media
    end

    def edit; end

    def create
      @product = Product.new(product_params)

      if @product.save
        handle_vimeo_operations('create')
        create_quickbooks_accounts
        redirect_to bpanel_media_path, notice: 'Media successfully created.'
      else
        render :new
      end
    end

    def update
      if @product.update(product_params)
        handle_vimeo_operations('update')
        create_or_update_quickbooks_item
        redirect_to bpanel_medium_path(@product), notice: 'Media successfully updated.'
      else
        render :edit
      end
    rescue StandardError => e
      redirect_to bpanel_media_path, alert: e.message
    end

    private

    def product_scope
      Product.media
    end

    def product_includes
      [media: :media_categories]
    end

    def resource_name
      'Media'
    end

    def index_path
      %i[bpanel media]
    end

    def filter_fields
      Media.bpanel_filter_fields
    end

    def delete_vimeo_videos(ids)
      vimeo_ids = Product.media.where(id: ids).includes(:media).flat_map do |product|
        [product.media.vimeo_file_id, product.media.vimeo_file_2_id]
      end.compact

      DeleteVimeoVideosJob.perform_later(vimeo_ids) if vimeo_ids.any?
    end

    def set_media_categories
      @media_categories = MediaCategory.active.pluck(:name, :id)
    end

    def set_associated_products
      @associated_products = Product.media_associated_products.map { |p| [titleize_string(p.title), p.id] }
    end

    def handle_vimeo_operations(operation)
      VimeoUploaderService.new(@product).upload_all

      vimeo_file_2_id = @product.media.vimeo_file_2_id
      if operation == 'update' && vimeo_file_2_id.present? && product_params[:media_attributes][:remove_file_2] == 'true'
        DeleteVimeoVideosJob.perform_later([vimeo_file_2_id])
        @product.media.update_column(:vimeo_file_2_id, nil)
      end
    end

    def product_params
      process_prices

      attrs =
        [
          :title, :short_description, :renewal_price, :product_type, :status,
          :sales_price, :sale_start_date, :sale_end_date, :acronym, :image, :image_cache,
          media_params
        ]
      params.require(:product).permit(attrs)
    end

    def media_params
      {
        media_attributes: [
          :id, :media_type, :access_type, :file, :file_2, :bundled,
          :file_cache, :file_2_cache, :remove_file_2, { product_ids: [], media_category_ids: [] }
        ]
      }
    end
  end
end
