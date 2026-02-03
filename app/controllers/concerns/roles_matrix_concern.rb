# frozen_string_literal: true

module RolesMatrixConcern
  extend ActiveSupport::Concern

  def restrict_manager_role
    return if true_user.administrative_right? || managing_client_or_himself?

    redirect_to [:bpanel, controller_name.to_sym], alert: 'You are not authorized to do this action.'
  end

  def fetch_users_based_on_role
    true_user.manager? ? User.client : User
  end

  def validate_user_role
    return if true_user.admin? || user_params[:role] == User::CLIENT_ROLE

    redirect_to %i[bpanel users],
                alert: "You are not authorized to create user of #{user_params[:role].capitalize} role."
  end

  def verify_superadmin
    return unless @user.administrative_right?

    redirect_to %i[bpanel users], alert: 'Cannot delete Admin.'
  end

  def managing_client_or_himself?
    @user.present? && (true_user.manager? && @user.client? || true_user == @user)
  end
end
