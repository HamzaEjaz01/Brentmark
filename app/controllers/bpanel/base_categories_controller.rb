# frozen_string_literal: true

module Bpanel
  class BaseCategoriesController < BaseController
    before_action :set_category, only: %i[show edit update confirm_before_destroy deactivate activate]

    def index
      @categories = category_class.latest(column: :is_active)
                                  .page(params[:page])
                                  .per(category_class::PER_PAGE)
    end

    def show; end

    def new
      @category = category_class.new
    end

    def edit; end

    def create
      @category = category_class.new(category_params)

      if @category.save
        redirect_to polymorphic_path([:bpanel, @category]), notice: "#{resource_name} successfully created."
      else
        render :new
      end
    end

    def update
      if @category.update(category_params)
        redirect_to polymorphic_path([:bpanel, @category]), notice: "#{resource_name} successfully updated."
      else
        render :edit
      end
    end

    def deactivate
      @category.update(is_active: false)
      redirect_to polymorphic_path([:bpanel, category_class]), notice: "#{resource_name} successfully destroyed."
    end

    def activate
      @category.update(is_active: true)
      redirect_to polymorphic_path([:bpanel, category_class]), notice: "#{resource_name} successfully activated."
    end

    def confirm_before_destroy
      unless @category.products.count.positive?
        redirect_to send("deactivate_bpanel_#{controller_name.singularize}_path", @category), method: :patch
      end
      @products = @category.products
    end

    private

    def set_category
      @category = category_class.find(params[:id])
    end

    def category_params
      params.require(category_class.model_name.param_key).permit(:name)
    end
  end
end
