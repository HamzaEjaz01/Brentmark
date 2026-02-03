# frozen_string_literal: true

module Bpanel
  class CouponCodesController < BaseController
    before_action :set_coupon_code, only: %i[show edit update destroy]

    def index
      @coupon_codes = CouponCode.latest.page(params[:page]).per(CouponCode::PER_PAGE)
    end

    def show
      @products = @coupon_code.products
    end

    def new
      @coupon_code = CouponCode.new
    end

    def edit; end

    def create
      @coupon_code = CouponCode.new(coupon_code_params)

      if @coupon_code.save
        redirect_to bpanel_coupon_codes_path, notice: 'Coupon Code successfully created.'
      else
        render :new
      end
    end

    def update
      if @coupon_code.update(coupon_code_params)
        redirect_to bpanel_coupon_code_path(@coupon_code), notice: 'Coupon Code successfully updated.'
      else
        render :edit
      end
    end

    def destroy
      @coupon_code.destroy
      redirect_to bpanel_coupon_codes_url, notice: 'Coupon Code successfully destroyed.'
    end

    private

    def set_coupon_code
      @coupon_code = CouponCode.find(params[:id])
    end

    def coupon_code_params
      format_datetime_params

      params
        .require(:coupon_code)
        .permit(:code, :discount_type, :discount_value, :expiry, :active_from, :redeem_times, product_ids: [])
    end

    def format_datetime_params
      params[:coupon_code][:expiry] = datetime_db_format(params[:coupon_code][:expiry])
      params[:coupon_code][:active_from] = datetime_db_format(params[:coupon_code][:active_from])
    end
  end
end
