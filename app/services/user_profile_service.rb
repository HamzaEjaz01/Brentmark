# frozen_string_literal: true

class UserProfileService
  attr_reader :user, :permitted_params, :password

  def initialize(user:, permitted_params: {})
    @user = user
    @permitted_params = permitted_params
    @password = permitted_params[:password]
  end

  def register_user(by_admin: false)
    update_user_and_send_registration_email(by_admin)
  end

  def update_profile
    user.skip_confirmation_notification!
    update_method = permitted_params[:password].present? ? :update_attributes : :update_without_password
    user.send(update_method, permitted_params)
    Quickbooks::CustomerService.new.update(user: user) if user.qb_id.present?
    update_user_instantly_and_skip_reconfirmation(user) unless user.unconfirmed_email.blank?
  end

  def delete
    if user.onelogin_id.present?
      onelogin_response = onelogin_service.delete_user(user_id: user.onelogin_id)

      user.destroy if onelogin_response.valid?
    else
      user.destroy
    end

    true
  rescue StandardError
    false
  end

  def assign_role_for_line_items(line_items:)
    grouped_line_items = line_items.group_by { |line_item| line_item[:product_id] }
    grouped_line_items.each do |_, collection|
      user_product_version = UserProductVersion.new(collection.first)
      next unless user_product_version.product.web_app?
      next unless user_product_version.valid?

      onelogin_service.assign_role_to_user(
        user_id: user.onelogin_id,
        link_host: user_product_version.product.fetch_link_host
      )
    end
  end

  def validate_profile
    user.reload.assign_attributes(permitted_params)
    raise ExceptionHandler::ServiceError, user.errors.full_messages.to_sentence unless user.valid?
  end

  def update_user_attributes(by_admin)
    user.customer_id = fetch_customer_id
    user.full_name = fetch_full_name(user)
    user.username = fetch_username(user)
    user.skip_confirmation! if by_admin
    user.save

    user
  end

  def update_user_and_send_registration_email(by_admin = false)
    user = update_user_attributes(by_admin)

    RegistrationMailer.welcome(user, user.password).deliver_later if by_admin
  end

  def update_user_instantly_and_skip_reconfirmation(user)
    user.email = user.unconfirmed_email
    user.unconfirmed_email = user.confirmation_token = nil
    user.confirmed_at = Time.zone.now
    user.skip_reconfirmation!
    user.save!
  end

  def fetch_customer_id
    customer_id = ''

    loop do
      customer_id = SecureRandom.random_number(99_999_9).to_s

      break unless User.exists?(customer_id: customer_id)
    end

    customer_id
  end

  def fetch_username(user)
    username = user.full_name

    loop do
      length = User.where(username: username).length
      username = length.to_i.positive? ? [username.split(' ').join('-'), length].join('-') : username

      break unless User.exists?(username: username)
    end

    username
  end

  def fetch_full_name(user)
    [user.first_name, user.last_name].join(' ')
  end

  private

  def onelogin_service
    @onelogin_service ||= OneloginManagementService.new(body: permitted_params)
  end

end
