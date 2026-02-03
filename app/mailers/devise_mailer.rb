# frozen_string_literal: true

class DeviseMailer < Devise::Mailer
  layout 'mailer'

  def confirmation_instructions(record, token, opts = {})
    mail = super
    subject = record.unconfirmed_email.blank? ? 'Welcome to Brentmark!' : 'Update Made to Your Profile'

    mail.subject = subject
    mail
  end
end
