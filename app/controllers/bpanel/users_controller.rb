# frozen_string_literal: true

module Bpanel
  class UsersController < BaseController
    include RolesMatrixConcern
    include UserImpersonateConcern

    before_action :set_user, only: %i[show edit update destroy impersonate new_note create_note
                                      send_invitation notification_emails
                                      confirm_email licensee_popup]
    before_action :verify_superadmin, only: %i[destroy]
    before_action :restrict_manager_role, only: %i[show edit update destroy destroy_multiple export_csv]
    before_action :validate_user_attributes, only: %i[update]
    before_action :validate_user_role, only: %i[create]
    before_action :fetch_user_subscriptions, only: %i[show edit]
    before_action :search_users, only: %i[index export_csv]
    before_action :set_user_activities, only: %i[show]

    def index
      @users = @users.page(params[:page]).per(User::PER_PAGE)
    end

    def new
      @user = User.new
    end

    def create
      permitted_params = user_params.merge(password: "#{SecureRandom.hex(User::PASSWORD_MIN_LENGTH / 2)}#")
      @user = User.new(permitted_params)

      if @user.valid?
        UserProfileService.new(user: @user, permitted_params: permitted_params).register_user(by_admin: true)
        return redirect_to %i[bpanel users], notice: 'User added successfully.'
      end

      render 'bpanel/users/new'
    end

    def show
      @order_history = @user.fetch_order_history.where(soft_delete: false).order(sort_column => sort_direction).group_by{ |order| order.created_at.year }
    end

    def edit
      @card = @user.user_card || @user.build_user_card
      @notification_emails = @user.notification_emails
      @notification_emails = @user.notification_emails.build if @notification_emails.blank?
    end

    def update
      if @user.valid? && @user.changed?
        UserProfileService.new(user: @user, permitted_params: user_params).update_profile
        Quickbooks::CustomerService.new.update(user: @user) if @user.qb_id.present?
        set_flash_message!
      end

      respond_to { |format| format.js }
    end

    def destroy
      if UserProfileService.new(user: @user).delete
        redirect_to %i[bpanel users], notice: 'User deleted successfully.'
      else
        redirect_to %i[bpanel users], alert: 'We are unable to delete this user for now.'
      end
    end

    def destroy_multiple
      return redirect_to %i[bpanel users], alert: 'No user selected.' if params[:user].blank?

      BulkDeleteUsersWorker.perform_async(bulk_user_id_params[:ids])
      redirect_to %i[bpanel users], notice: 'Your request is in progress.'
    end

    def export_csv
      user_ids = bulk_user_id_params[:ids].presence || @users.ids
      csv_file = CsvExporterService.new(fetch_users_based_on_role, user_ids).call
      if csv_file.nil?
        redirect_to bpanel_users_path, alert: 'Something went wrong. Please try again.'
      else
        send_data csv_file, filename: "users-#{Time.zone.now}.csv"
      end
    end

    def new_note
      @note = @user.notes.build

      respond_to do |format|
        format.html
        format.js
      end
    end

    def create_note
      params[:note] = params[:note].merge(creator_id: true_user.id)
      @note = @user.notes.create(params.require(:note).permit(:subject, :content, :creator_id))

      respond_to do |format|
        if @note.save
          format.html { return redirect_to bpanel_user_path(@user), notice: 'Note is successfully created.' }
        else
          format.html { render :new }
        end
        format.js
      end
    end

    def send_invitation
      @user.send_invitation
      redirect_to %i[bpanel users], notice: 'An email with confirmation instruction has been sent to user.'
    end

    def notification_emails
      @user.assign_attributes(user_params)

      if @user.save(validate: false)
        flash.now[:notice] = 'User notification emails updated successfully.'
      end

      @notification_emails = @user.notification_emails
      @notification_emails = @user.notification_emails.build if @notification_emails.blank?

      respond_to { |format| format.js }
    end

    def confirm_email
      @user.assign_attributes(confirmed_at: Time.zone.now)

      if @user.save(validate: false)
        flash[:notice] = 'Email has been confirmed successfully.'
      else
        flash[:alert] = 'Something went wrong. Please try again.'
      end

      redirect_to %i[bpanel users]
    end

    def licensee_popup
      licensee_ids = @user.user_licensees_ids
      @user_licensees = User.where(id: licensee_ids)

      @subscriptions_count = @user_licensees.joins(:user_product_versions).group(:user_id).count
    end

    def licensee_popup
      licensee_ids = @user.user_licensees_ids
      @user_licensees = User.where(id: licensee_ids)

      @subscriptions_count = @user_licensees.joins(:user_product_versions).group(:user_id).count
    end

    private

    def user_params
      permit_params =
        [:email, :first_name, :last_name, :username, :phone, :company_name, :address_line1, :address_line2, :city,
         :state, :zip_code, :role, :country, :portal_policy, :password, :password_confirmation, :payment_method,
         :other_payment_method, :extension, :email_sent, :by_admin, notification_emails_params]

      params.require(:user).permit(permit_params)
    end

    def notification_emails_params
      {
        notification_emails_attributes: %i[id email_address _destroy]
      }
    end

    def bulk_user_id_params
      params.fetch(:user, {}).permit(ids: [])
    end

    def set_user
      @user = User.find(params[:id])
    end

    def register_user
      return unless @response.valid?

      user_service.register do |success, failiure|
        success.call do
          @user.update_attribute('onelogin_id', @response.data.id)
          redirect_to %i[bpanel users], notice: 'User added successfully.'
        end
        failiure.call { render 'bpanel/users/new' }
      end
    end

    def validate_user_attributes
      @user.assign_attributes(user_params.except(:password, :password_confirmation))

      return if user_params[:password].blank? || user_params[:password_confirmation].blank?

      @user.assign_attributes(user_params)
    end

    def set_flash_message!
      flash.now[:notice] = 'User updated successfully.'
    end

    def fetch_user_subscriptions
      @subscriptions =
        @user
        .user_product_versions
        .includes(:product_version, :product, :payment, :versions, product_license: :user).group_by(&:product_id)
    end

    def search_users
      @users = user_filter_service.call
    end

    def user_filter_service
      user_filter_service ||= UserFilterService.new(params, fetch_users_based_on_role, sort_column, sort_direction)
    end

    def set_user_activities
      @user_activities = @user.activities.includes(:loggable).latest(column: :created_at).group_by { |act| act.created_at.year }
    end
  end
end
