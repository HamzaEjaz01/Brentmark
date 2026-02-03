# frozen_string_literal: true

module Bpanel
  class UserProductVersionsController < BaseController
    include RolesMatrixConcern

    before_action :restrict_manager_role, only: %i[export_csv]
    before_action :set_user_product_version, only: %i[update renew_subscription new_note create_note
                                                      subscription_with_same_expiry
                                                      manual_renew_subscription destroy]
    before_action :validate_bulk_actions, only: %i[bulk_update bulk_renew]
    before_action :search_subscriptions, only: %i[index export_csv send_bulk_invitation bulk_invitations_popup]
    before_action :set_user, only: %i[user_subscriptions]
    before_action :set_subscriptions, only: %i[user_subscriptions]
    before_action :expiry_format, only: %i[bulk_update]

    def index
      apply_filters if params[:filter].present?

      subscription_user_ids = @subscriptions.map(&:user_id).uniq
      @show_send_invitation = User.imported_non_invited_users(subscription_user_ids).count.positive?
      @show_resend_invitation = User.imported_invited_users(subscription_user_ids).count.positive?

      apply_grouping
    end

    def export_csv
      apply_filters if params[:filter].present?

      csv_file = CsvExporterService.new(UserProductVersion, @subscriptions.ids).call
      if csv_file.nil?
        redirect_to bpanel_user_product_versions_path, alert: 'Something went wrong. Please try again.'
      else
        send_data csv_file, filename: "client-subscriptions-#{Time.zone.now}.csv"
      end
    end

    def update
      expiry = params['user_product_version']['expiry']
      splited_expiry = expiry.split('-') if expiry.present?
      path = bpanel_user_path(@user_product_version.user)

      if @user_product_version.update(user_product_version_params)
        if expiry.present? && splited_expiry.last.length == 2
          new_year = '20' + splited_expiry.last
          new_expiry = splited_expiry[0,2].reverse
          new_expiry << new_year
          @user_product_version.update(expiry: new_expiry.join('-'))
        end
        license_management_service(@user_product_version)
          .assign_owner_license_on_cancel(params[:user_product_version][:status])
        onelogin_service
          .disable_user(user: @user_product_version.user, message: params[:user_product_version][:message])

        if expiry.present?
          redirect_to path
        end

        flash[:notice] = 'Subscription successfully updated.'
      else
        flash[:alert] = 'Something went wrong, please try later.'
      end

      respond_to do |format|
        format.html { redirect_to path }
        format.js
      end
    end

    def renew_subscription
      @old_expiry = @user_product_version.expiry
      user = @user_product_version.user
      user.cash! if user.credit_card? && user.user_card.nil?

      @user_product_version = if !user.credit_card?
                                user_product_version_service
                                  .renew_manual_subscription(
                                    user_product_version: @user_product_version, by_admin: true, generate_qb_invoice: false
                                  )
                              elsif user.valid_credit_card?
                                user_product_version_service
                                  .renew_subscription(user_product_version: @user_product_version, by_admin: true)
                              else
                                @user_product_version
                              end
    end

    def bulk_update
      UserProductVersion
        .where(id: bulk_user_product_version_params[:ids])
        .update_all(bulk_update_params)

      redirect_back(
        fallback_location: bpanel_user_path(bulk_user_product_version_params[:user_id]),
        notice: 'Bulk action is successfully completed.'
      )
    end

    def bulk_renew
      user = User.find_by(id: bulk_user_product_version_params[:user_id])
      @can_renew_with_card = user.valid_credit_card?
      return unless @can_renew_with_card || !user.credit_card?

      BulkRenewWorker.perform_async(bulk_user_product_version_params[:ids], user.payment_method, true)
      flash[:notice] = 'Bulk renew is in progress.'

      render(js: "window.location = '#{bpanel_user_path(user)}'") && return
    end

    def user_subscriptions; end

    def new_note
      @note = @user_product_version.notes.build

      respond_to do |format|
        format.js
      end
    end

    def create_note
      params[:note] = params[:note].merge(creator_id: true_user.id)
      @note = @user_product_version.notes.create(params.require(:note).permit(:subject, :content, :creator_id))

      respond_to do |format|
        format.js if @note.save && @user_product_version.free!
      end
    end

    def subscription_with_same_expiry
      @subscriptions = UserProductVersion
                       .fetch_records(@user_product_version.expiry,
                                      @user_product_version.product_id, @user_product_version.user_id)
      @subscriptions = if params[:user_product_version][:payment_status] == 'pending'
                         @subscriptions.pending
                       elsif params[:user_product_version][:payment_status] == 'paid'
                         @subscriptions.paid
                       elsif params[:user_product_version][:payment_status] == 'free'
                         @subscriptions.free
                       else
                         @subscriptions
                       end

      respond_to do |format|
        format.js
      end
    end

    def bulk_invitations_popup
      @user_emails = subscription_users.pluck(:email)
      respond_to do |format|
        format.js
      end
    end

    def send_bulk_invitation
      user_ids = subscription_users.pluck(:id)

      SendInvitationsWorker.perform_async(user_ids, params[:resend_invitation])
      flash[:notice] = 'Your request is in progress.'
      render(js: "window.location = '#{bpanel_user_product_versions_path}'") && return
    end

    def manual_renew_subscription
      @old_expiry = @user_product_version.expiry
      user_product_version_service.renew_manual_subscription(user_product_version: @user_product_version,
                                                             by_admin: true, generate_qb_invoice: false)
    end

    def bulk_manual_renew
      BulkRenewWorker.perform_async(bulk_user_product_version_params[:ids], :manual, true)

      redirect_to bpanel_user_path(bulk_user_product_version_params[:user_id]),
                  notice: 'Bulk renew is in progress.'
    end

    def destroy
      user = @user_product_version.user

      if @user_product_version.owner_license?
        UnassignExpireLicense.perform_async(@user_product_version.id, true)
        flash[:notice] = 'Your request is in progress.'
      else
        flash[:notice] = 'Subscription successfully destroyed.'
        @user_product_version.destroy
      end

      render(js: "window.location = '#{bpanel_user_path(user)}'") && return
    end

    private

    def subscription_users
      apply_filters if params[:filter].present?
      subscription_users_ids = @subscriptions.map(&:user_id).uniq

      if params[:resend_invitation] == 'false'
        User.imported_non_invited_users(subscription_users_ids)
      elsif params[:resend_invitation] == 'true'
        User.imported_invited_users(subscription_users_ids)
      end
    end

    def filter
      params
        .fetch(:filter, {})
        .permit(UserProductVersion.filter_fields).to_h
        .delete_if { |_, value| value.blank? }
    end

    def user_product_version_params
      if params[:user_product_version][:expiry].present?
        params[:user_product_version][:expiry] =
          date_db_format(params[:user_product_version][:expiry])
      end
      if params[:user_product_version][:payment_status] == 'paid'
        params[:user_product_version] =
          params[:user_product_version].merge(renewal_reminder_notifier: false, new_purchase: false)
      end
      params.require(:user_product_version).permit(:status, :payment_status, :expiry,
                                                   :show_install_update, :renewal_reminder_notifier, :new_purchase)
    end

    def bulk_user_product_version_params
      params.require(:user_product_version).permit(:user_id, :attribute, :action, ids: [])
    end

    def set_user_product_version
      @user_product_version = UserProductVersion.find(params[:id])
    end

    def apply_filters
      if params[:filter_by_month].present?
        @subscriptions = @subscriptions.filter_by_month(params[:filter_by_month])
      end

      return if params[:filter][:status].blank?

      @subscriptions = @subscriptions.filter_by_status(params[:filter][:status])
    end

    def apply_grouping
      @subscriptions =
        Kaminari
        .paginate_array(
          @subscriptions
          .client_only
          .group_by { |subscription| [subscription.user_id, subscription.product_id] }
          .values
        )
        .page(params[:page]).per(User::PER_PAGE)
    end

    def user_product_version_service
      @user_product_version_service ||= UserProductVersionService.new
    end

    def validate_bulk_actions
      return if params[:user_product_version].present? && params[:user_product_version][:ids].present?

      redirect_to(
        bpanel_user_path(bulk_user_product_version_params[:user_id]), alert: 'No subscriptions selected.'
      )
    end

    def onelogin_service
      @onelogin_service ||= OneloginManagementService.new(body: current_user)
    end

    def search_subscriptions
      @products = Product.latest(column: :title, sort: :asc)
      @subscriptions =
        Searchable.call(klass_relation: UserProductVersion, filter: filter, search_term: params[:term])
                  .includes(:user, :product, :product_version)
    end

    def set_user
      @user = User.find(params[:user_id])
    end

    def set_subscriptions
      @subscriptions =
        @user
        .user_product_versions
        .includes(:product_version, :product, :payment, :versions).group_by(&:product_id)
    end

    def expiry_format
      return unless params[:attribute] == 'expiry'

      params[:value] = datetime_db_format(params[:value])

      unless begin
                DateTime.parse(params[:value].to_s)
             rescue StandardError
               false
              end
        redirect_back(
          fallback_location: bpanel_user_path(bulk_user_product_version_params[:user_id]),
          alert: 'Expiry invalid date time format.'
        )
      end
    end

    def license_management_service(user_product_version)
      @license_management_service ||= LicenseManagmentService.new(user_product_version: user_product_version)
    end

    def bulk_update_params
      attributes = { params[:attribute] => params[:value] }
      if params[:attribute] == 'payment_status' && params[:value] == 'paid'
        attributes = attributes.merge(renewal_reminder_notifier: false, new_purchase: false)
      end

      attributes
    end
  end
end
