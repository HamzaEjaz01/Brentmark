# frozen_string_literal: true

class NotificationMailer < ApplicationMailer
  add_template_helper(NotificationHelper)

  def notification_email(notification, user)
    @user = user
    @notification = notification
    emails = @user.notification_emails.pluck(:email_address)
    emails.push(@user.email)
    @signature = @notification.signature
    from_email = @signature.curator? ? "Brentmark <#{CURATOR_NOTIFICATION_EMAIL}>" : "Brentmark <#{MANDRIL_DEFAULT_FROM}>"
    mail to: emails, subject: build_subject(@notification.subject), from: from_email
  end
end
