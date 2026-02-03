# frozen_string_literal: true

class RegistrationMailer < ApplicationMailer
  def welcome(user, password, existing_user = false)
    @user = user
    @password = password
    @existing_user = existing_user

    mail to: user.email, subject: build_subject('Welcome to Brentmark!')
  end
end
