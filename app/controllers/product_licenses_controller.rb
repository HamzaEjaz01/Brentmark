# frozen_string_literal: true

class ProductLicensesController < ApplicationController
  layout 'dashboard'

  before_action :authenticate_user!
  before_action :set_product, only: %i[show]
  before_action :set_user_product_version, only: %i[new create]
  before_action :set_product_license, only: %i[destroy]

  def show
    @user_product_versions = current_user.product_licenses_for(@product.id)
  end

  def new
    respond_to do |format|
      format.js
      format.html { redirect_to dashboard_path, alert: 'The requested action format is not supported.' }
    end
  end

  def create
    product_license = license_managment_service.call(current_user)

    if product_license.valid?
      flash[:notice] = 'License has been assigned successfully.'
    else
      flash[:alert] = [product_license.errors.full_messages.to_sentence, '.'].join
    end

    redirect_to product_license_path(purchased_product_id: @user_product_version.product)
  end

  def destroy
    @product_license.destroy

    redirect_back(
      fallback_location: params[:from_admin].present? ? bpanel_user_path(params[:user]) : product_license_path(purchased_product_id: @product_license.product),
      notice: 'Product License successfully Unassigned.'
    )
  end

  private

  def set_product
    @product = Product.find(params[:purchased_product_id])
  end

  def user_params
    params.require(:user).permit(:first_name, :last_name, :email, :by_admin, :email_sent)
  end

  def set_user_product_version
    @user_product_version = UserProductVersion.find(params[:user_product_version_id])
  end

  def license_managment_service
    @license_managment_service ||= LicenseManagmentService.new(user_product_version: @user_product_version,
                                                               user_params: user_params)
  end

  def set_product_license
    @product_license = ProductLicense.find(params[:id])
  end
end
