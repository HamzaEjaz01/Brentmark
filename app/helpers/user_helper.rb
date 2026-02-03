# frozen_string_literal: true

module UserHelper
  def resource_name
    :user
  end

  def fetch_resource(resource)
    resource || User.new
  end

  def devise_mapping
    Devise.mappings[:user]
  end

  def fetch_selected_country(user)
    return user.country if user.country.present?

    User::DEFAULT_COUNTRY
  end

  def fetch_us_information(key)
    User.fetch_us_information(key)
  end

  def fetch_user_roles
    return User::USER_ROLES if true_user.admin?

    User::USER_ROLES.select { |role| role.actual_value == User::CLIENT_ROLE }
  end

  def fetch_invitation_type
    User.invitation_types if true_user.admin?
  end

  def pad_integer(number, padding_count = 2, padding_char = '0')
    number.to_s.rjust(padding_count, padding_char)
  end

  def show_dashboard_header?(user)
    return unless user

    user.updated_password || !user.email_sent || (true_user.admin? && true_user != user)
  end

  def edit_user_by_admin?
    true_user.admin? && true_user.id != current_user.id
  end

  def subscription_based_roles(user)
    return if !user.client?

    roles = []
    roles.push('Membership') if user.active_member?
    roles.push('Subscription') if UserProductVersion.fetch_user_purchases(user).present?

    roles.join(', ')
  end

  def show_discount_details(coupon)
    if coupon.nil?
      "-"
    elsif coupon.discount_type == "cash"
      "$#{coupon.discount_value}"
    elsif coupon.discount_type == "percentage"
      "#{coupon.discount_value}%"
    end
  end
end
