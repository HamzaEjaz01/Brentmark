# frozen_string_literal: true

class BulkDeleteUsersWorker
  include Sidekiq::Worker

  def perform(user_ids)
    users = User.where(id: user_ids)
    deleted_user_ids = []

    users.each do |user|
      next if user.administrative_right?

      if user.onelogin_id.present?
        response = onelogin_service.delete_user(user_id: user.onelogin_id)
        deleted_user_ids.push(user.id) if response.valid?
      else
        deleted_user_ids.push(user.id)
      end
    end

    User.destroy_by(id: deleted_user_ids)
  end

  private

  def onelogin_service
    @onelogin_service ||= OneloginManagementService.new
  end
end
