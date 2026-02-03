# frozen_string_literal: true

class PortalPoliciesController < ApplicationController
  before_action :set_user, only: %i[accept_portal_policy]
  before_action :validate_params_presence, only: %i[show]

  layout 'my_account'

  def show
    respond_to do |format|
      format.js
      format.html
    end
  end

  def download_pdf
    send_file Rails.root.join('public', 'files',
                              'Software-Subscription-Agreement.2020.pdf')
  end

  def accept_portal_policy
    if @user.update(portal_policy: params[:user][:portal_policy], accepted_portal_policy_at: Time.zone.now)
      (redirect_to reset_password_profile_path(user_id: @user) and return) if show_reset_password_screen?(@user)

      redirect_to dashboard_path
    else
      redirect_to portal_policy_path(new_user: 'false'), alert: 'Portal Policy must be accepted to proceed.
        Please contact Brentmark at info@brentmark.live if you have any questions. Thank you.'
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def validate_params_presence
    return if params[:user].present? || params[:new_user].present?

    redirect_to root_path, alert: 'Can not proceed because required data is missing.'
  end
end
