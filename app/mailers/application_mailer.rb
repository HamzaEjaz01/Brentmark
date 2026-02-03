# frozen_string_literal: true

class ApplicationMailer < ActionMailer::Base
  default from: "Brentmark <#{MANDRIL_DEFAULT_FROM}>"
  append_view_path Rails.root.join('app', 'views', 'mailers')

  layout 'mailer'

  def build_subject(content)
    "Brentmark | #{content}"
 end
end
