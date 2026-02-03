# frozen_string_literal: true

class MaintainOneloginUsers
  include Sidekiq::Worker

  def perform
    expired_subs_users = User.subscriptions('<')
    active_subs_users = User.subscriptions('>')

    expired_subs_users.each do |user|
      next if user.id.in?(active_subs_users.map(&:id))

      response = onelogin_service.delete_user(user_id: user.onelogin_id)
      user.update(onelogin_id: nil) if response.valid?
    end
  end

  def onelogin_service
    @onelogin_service ||= OneloginManagementService.new
  end
end
