# frozen_string_literal: true

class AdministratorConstraint
  def matches?(request)
    current_user = request.env['warden'].user(:user)

    current_user.present? && current_user.admin?
  end
end
