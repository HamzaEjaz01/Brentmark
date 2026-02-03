# frozen_string_literal: true

class SendInvitationsWorker
  include Sidekiq::Worker

  def perform(user_ids, resend_invitation)
    users = User.where(id: user_ids)

    users.each do |user|
      user.reload
      if resend_invitation == 'true'
        user.imported && user.email_sent && !user.sign_in && user.send_invitation
      else
        user.imported && !user.email_sent && !user.sign_in && user.send_invitation
      end
    end
  end
end
