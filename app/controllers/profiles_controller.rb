# frozen_string_literal: true

class ProfilesController < ApplicationController
  layout 'dashboard'

  before_action :authenticate_user!, except: %i[update_email_subscription unsubscribe]
  before_action :accepted_portal_policy, except: %i[reset_password update_password update_email_subscription unsubscribe]
  before_action :set_user, only: %i[toggle_marketting_emails_subscription reset_password update_password update]
  before_action :verify_status, only: %i[toggle_marketting_emails_subscription]
  before_action :set_user_from_token, only: %i[unsubscribe update_email_subscription]

  def show
    @order_history = current_user.fetch_order_history.order(sort_column => sort_direction).group_by{ |o| o.created_at.year }
  end

  def toggle_marketting_emails_subscription
    @user.update_attribute('email_optin', !@user.email_optin)
    @status = @user.email_optin? ? t('marketting_emails.unsubscribed') : t('marketting_emails.subscribed')

    respond_to do |format|
      format.html { email_optin_html_request }
      format.js
    end
  end

  def reset_password; end

  def update_password
    if @user.update(user_params)
      sign_in(@user, bypass: true)
      (redirect_to portal_policy_path(new_user: 'false') and return) if show_portal_policy(@user)

      redirect_to (@user.admin? || @user.manager?) ? bpanel_root_path : dashboard_path, notice: 'Password updated successfully.'
    else
      render :reset_password
    end
  end

  def update
    respond_to do |format|
      if @user.update(user_params)
        flash[:notice]  = 'Profile updated successfully.'
        format.html { redirect_to (@user.admin? || @user.manager?) ? bpanel_root_path : dashboard_path, notice: flash[:notice] }
        format.js { render js: 'window.location.reload();' }
      else
        format.html { render :reset_password }
      end
    end
  end

  def unsubscribe; end

  def update_email_subscription
    return redirect_to(unsubscribe_profile_path(key: @user.secret_unsubscribe), alert: 'Email does not match.') if @user.email != params[:user][:email]

    if @user.update(user_params)
      redirect_to(root_path, notice: 'Unsubscribed to email notifications successfully.')
    else
      render :unsubscribe
    end
  end

  private

  def user_params
    params.require(:user).permit(:password, :password_confirmation, :updated_password,
                                 :resetting_password, :curator_product_email, :portal_product_email,
                                 :portal_marketing_email, :curator_marketing_email)
  end


  def set_user
    @user = User.find(params[:user_id])
  end

  def email_optin_html_request
    redirect_to(root_path, notice: "You have successfully #{@status.capitalize} to Email (Opt-in) service.")
  end

  def verify_status
    return if params[:unsubscribed].blank? || @user.email_optin?

    redirect_to(root_path, alert: 'You have already unsubscribed to Email (Opt-in) service.')
  end

  def set_user_from_token
    @user = User.find {|u| u.secret_unsubscribe == params[:key]}

    redirect_to(root_path, alert: 'Invalid token.') unless @user
  end
end
