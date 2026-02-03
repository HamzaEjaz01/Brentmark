# frozen_string_literal: true

class AdminMailer < ApplicationMailer

  def quickbooks_token_expired
    @reconnect_url = bpanel_quickbooks_connect_url
    @environment = Rails.env.capitalize
    
    mail to: QUICKBOOKS_EXPIRATION_EMAILS.split(','), subject: build_subject("[#{@environment}] QuickBooks authorization expired")
  end
end
