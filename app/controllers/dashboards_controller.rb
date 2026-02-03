# frozen_string_literal: true

class DashboardsController < ApplicationController
  layout 'dashboard'

  before_action :authenticate_user!
  before_action :accepted_portal_policy
  before_action :set_user_product_version,
                only: %i[product_updates download_update online_invoice_popup]
  before_action :set_product,
                only: %i[launch_app download_publication membership_content]
  before_action :set_and_validate_product_version,
                only: %i[toggle_autorenew manual_renew_subscription]
  before_action :validate_user_product_version, only: %i[download_publication]
  before_action :validate_user_card, only: %i[bulk_manual_renew]
  before_action :validate_product_action, only: %i[launch_app download_update product_updates membership_content]
  before_action :validate_user_card, only: %i[bulk_manual_renew]

  rescue_from ExceptionHandler::ServiceError, with: :service_error

  def show
    @user_product_versions = UserProductVersion.fetch_user_purchases(current_user).where.not(products: { product_type: :media })
    @user_product_versions = @user_product_versions&.group_by(&:product_id)
    @licensed_products = current_user.licensed_products
    @memberships = UserProductVersion.memberships_for(current_user)
    @memberships = @memberships&.group_by(&:product_id)
    @alerts = current_user.unacknowledged_alerts.latest if true_user.client?
  end

  def product_updates
    @latest_version = ProductVersion.fetch_last_version_of_product(@user_product_version.product_id)
  end

  def download_update
    product_version = ProductVersion.fetch_last_version_of_product(@user_product_version.product_id)
    files, count = product_version.fetch_attachments

    if @user_product_version.update_product_version(@user_product_version.product, @user_product_version.user, product_version.id)
      count > 1 && send_zip_folder(files)
      count == 1 && send_data(files.attachment.read, filename: "#{files.file_name}")
    end
  end

  def toggle_autorenew
    @user_product_version.update(autorenew: !@user_product_version.autorenew)

    respond_to { |format| format.js }
  end

  def manual_renew_subscription
    if !@user_product_version.user.credit_card?
      user_product_version_service.renew_manual_subscription(user_product_version: @user_product_version)
    else
      user_product_version_service.renew_subscription(user_product_version: @user_product_version)
    end

    redirect_to dashboard_path, notice: 'Subscription has been renewed!'
  end

  def launch_app
    @response = onelogin_service.launch_app(
      user: current_user, password: ONELOGIN_PASSWORD, product: @product, request: request
    )

    flash[:alert] = t(".error") unless @response.valid?
  end

  def browser_instructions; end

  def membership_content
    redirect_to redirect_to_membership_content
  end

  def auto_renew_popup
    @user_product_versions =
      current_user
      .user_product_versions
      .where(product_id: params[:product_id], expiry: params[:expiry], payment_status: params[:payment_status])

    @toggleable = @user_product_versions.where(autorenew: false)
  end

  def set_auto_renew
    user_product_versions =
      current_user
      .user_product_versions
      .where(product_id: params[:product_id], expiry: params[:expiry], payment_status: params[:payment_status])

    if params[:turn_off].to_i.positive?
      user_product_versions.update_all(autorenew: false)
    else
      user_product_versions.where(autorenew: false).limit(params[:quantity]).update_all(autorenew: true)
    end

    redirect_to(dashboard_path, notice: 'Auto Renew has been set successfully.')
  end

  def manual_renew_popup
    @user_product_versions =
      current_user
      .user_product_versions
      .where(product_id: params[:product_id], expiry: params[:expiry], payment_status: params[:payment_status])

    @renewable = @user_product_versions.where(autorenew: false)
  end

  def bulk_manual_renew
    user_product_version_ids =
      current_user
      .user_product_versions
      .where(
        product_id: params[:product_id], expiry: params[:expiry],
        autorenew: false, payment_status: params[:payment_status]
      )
      .limit(params[:quantity]).ids

    BulkRenewWorker.perform_async(user_product_version_ids, current_user.payment_method)
    redirect_to(dashboard_path, notice: 'Renew process is in progress.')
  end

  def download_publication
    product_attachment = @product.product_attachment
    send_data(product_attachment.attachment.read, type: 'application/pdf', filename: product_attachment.file_name)
  end

  def acknowledge_alerts
    AlertService.new(current_user).acknowledge!

    head :ok
  end

  def online_invoice_popup
    respond_to do |format|
      format.html { redirect_to products_path, alert: 'The requested action format is not supported.'}
      format.js
    end
  end

  private

  def set_product
    @product = Product.find(params[:purchased_product_id])
  end

  def set_user_product_version
    @user_product_version = UserProductVersion.includes(:product).find(params[:id])
  end

  def set_and_validate_product_version
    @user_product_version = UserProductVersion.find(params[:purchased_product_id])
    return if @user_product_version.owner?(current_user)

    redirect_to root_path, alert: 'You are not authorize to access this page.'
  end

  def validate_user_product_version
    return if user_product_version.present?

    redirect_to root_path, alert: 'You are not authorize to access this page.'
  end

  def user_product_version
    @product = @user_product_version&.product || @product
    UserProductVersion.find_by(user_id: current_user.id, product_id: @product.id)
  end

  def service_error(error = nil)
    flash[:alert] = error.message
    redirect_to dashboard_path
  end

  def validate_expiry
    return unless @user_product_version.expired?

    redirect_to dashboard_path, alert: 'This product subscription has been expired.'
  end

  def user_product_version_service
    @user_product_version_service ||= UserProductVersionService.new
  end

  def onelogin_service
    @onelogin_service ||= OneloginManagementService.new(body: current_user)
  end

  def send_zip_folder(files)
    zipfile = File.open(GenerateZip.call(files: files))
    file_name = files.keys.first
    index = file_name.rindex('.')
    folder_name = file_name.slice(0, index)
    send_data(zipfile.read, type: 'zip', filename: "#{folder_name}.zip")
    zipfile.close
  end

  def validate_user_card
    return unless current_user.credit_card?
    return redirect_to dashboard_path, alert: 'Subscription could not be renewed, Kindly check your credit card.' unless current_user.valid_credit_card?
  end

  def validate_product_action
    return if ProductLicense.find_by(user_id: current_user.id, product_id: @product.present? ? @product.id : UserProductVersion.find(params["id"]).product.id).present?

    redirect_to root_path, alert: 'You are not authorize to access this page.'
  end
end
