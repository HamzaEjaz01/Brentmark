# frozen_string_literal: true

module Bpanel
  class BaseProductsController < BaseController
    before_action :set_product, only: %i[show edit update deactivate activate]
    before_action :format_datetime_params, only: %i[create update]
    before_action :search_products, only: %i[index export_csv]

    def deactivate
      @product.update(is_active: false)
      redirect_to index_path, notice: "#{resource_name} successfully destroyed."
    end

    def activate
      @product.update(is_active: true)
      redirect_to index_path, notice: "#{resource_name} successfully activated."
    end

    def destroy_all
      return redirect_to index_path, alert: "No #{resource_name.downcase} selected." if params[:product].blank?

      subscribed_ids = UserProductVersion.where(product_id: bulk_product_id_params[:ids]).pluck(:product_id)
      to_delete = bulk_product_id_params[:ids] - subscribed_ids.uniq.map(&:to_s)

      product_scope.where(id: subscribed_ids).update_all(is_active: false)
      delete_vimeo_videos(to_delete)

      product_scope.destroy_by(id: to_delete)

      redirect_to index_path, notice: "#{resource_name.pluralize} successfully destroyed."
    end

    def export_csv
      product_ids = bulk_product_id_params[:ids].presence || @products.ids

      csv_file = CsvExporterService.new(product_scope, product_ids).call
      if csv_file.nil?
        redirect_to index_path, alert: 'Something went wrong. Please try again.'
      else
        send_data csv_file, filename: "#{resource_name.downcase.pluralize}-#{Time.zone.now}.csv"
      end
    end

    def create_or_update_quickbooks_item
      item_service = Quickbooks::ItemService.new(@product)
      if @product.qb_sales_item_id.present? || @product.qb_renewal_item_id.present?
        item_service.update_item
      else
        create_quickbooks_accounts
      end
    end

    def sort
      params[:item_ids].each_with_index do |id, index|
        product_scope.where(id: id).update_all(position: index + 1)
      end

      head :ok
    end

    private

    def set_product
      @product = product_scope.includes(product_includes).find(params[:id])
    end

    def bulk_product_id_params
      params.fetch(:product, {}).permit(ids: [])
    end

    def format_datetime_params
      params[:product][:sale_start_date] = date_db_format(params[:product][:sale_start_date])
      params[:product][:sale_end_date] = date_db_format(params[:product][:sale_end_date])
    end

    def search_products
      @products = Searchable.call(
        klass_relation: product_scope.includes(:category, media: :media_categories),
        search_term: params[:term],
        filter: filter,
        sort: { column: sort_column, sort: sort_direction }
      )
    end

    def set_price_format(price_param)
      return if price_param.blank?

      price_param = round_off_price(price_param)
    end

    def process_prices
      set_price_format(params[:product][:renewal_price])
      set_price_format(params[:product][:discount_price])
      set_price_format(params[:product][:sales_price])
    end

    def create_quickbooks_accounts
      Quickbooks::ItemService.new(@product).sales_item_id
      Quickbooks::ItemService.new(@product).renewal_item_id
    end

    def filter
      params.fetch(:filter, {}).permit(filter_fields).to_h.delete_if { |_, value| value.blank? }
    end

    # === Abstract methods to be defined in child classes ===

    def product_scope
      raise NotImplementedError
    end

    def resource_name
      raise NotImplementedError
    end

    def index_path
      raise NotImplementedError
    end

    def delete_vimeo_videos(_ids)
      # Optional override
    end
  end
end
