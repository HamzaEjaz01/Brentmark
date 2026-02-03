module Bpanel
  class QuickbooksController < BaseController

    def connect
      state = SecureRandom.hex(15)
      session[:quickbooks_oauth_state] = state

      redirect_to QB_OAUTH2_CONSUMER.auth_code.authorize_url(
        redirect_uri: callback_url,
        response_type: 'code',
        scope: 'com.intuit.quickbooks.accounting com.intuit.quickbooks.payment',
        state: state
      )
    end

    def callback
      if params[:state].blank? || session[:quickbooks_oauth_state].blank? || params[:state] != session.delete(:quickbooks_oauth_state)
        return redirect_to bpanel_root_path, alert: 'Invalid or expired QuickBooks session. Please try connecting again.'
      end

      token = QB_OAUTH2_CONSUMER.auth_code.get_token(params[:code], redirect_uri: callback_url)

      QbCredential.first_or_initialize.update!(
        access_token: token.token,
        refresh_token: token.refresh_token
      )

      redirect_to bpanel_root_path, notice: 'QuickBooks connected successfully.'
    rescue OAuth2::Error => e
      redirect_to bpanel_root_path, alert: "QuickBooks OAuth failed: #{e.message}"
    end

    private

    def callback_url
      "#{Rails.application.credentials.dig(Rails.env.to_sym, :domain)}bpanel/quickbooks/callback"
    end
  end
end
