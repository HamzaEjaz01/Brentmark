# frozen_string_literal: true

module UserImpersonateConcern
  extend ActiveSupport::Concern

  def impersonate
    return redirect_to root_path, alert: 'You are not authorized to do this action.' if true_user.manager?

    impersonate_user(@user)
    redirect_to root_path
  end

  def stop_impersonating
    stop_impersonating_user
    redirect_to root_path
  end
end
