# frozen_string_literal: true

class QuickbooksWebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token
  rescue_from ExceptionHandler::WebhookError, with: :webhook_exception_notification if Rails.env.production?

  def webhook
    web_hook_name = web_hooks[PAYMENT_WEBHOOK_VERIFICATION_TOKEN]

    send(web_hook_name) if respond_to?(web_hook_name.to_sym, true)

    head 200, content_type: 'text/html'
  end

  private

  def payment_succcess
    valid_webhook_request =
      WebhooksVerifier.verify_webhook(
        request_body,
        request.headers['HTTP_INTUIT_SIGNATURE'],
        PAYMENT_WEBHOOK_VERIFICATION_TOKEN
      )

    return unless valid_webhook_request

    events = parsed_data
    unless events.is_a?(Array)
      raise ExceptionHandler::WebhookError, "Invalid CloudEvents webhook format."
    end

    events.each do |event|
      next unless event["type"]&.start_with?("qbo.payment.")

      payment_id = event["intuitentityid"]
      qb_payment = qb_payment_service.fetch_by_id(payment_id)
      external_invoice_id = qb_payment.line_items.first[:linked_transactions].first[:txn_id]
      db_payment = Payment.find_by(external_invoice_id: external_invoice_id)

      if db_payment.blank?
        logger.tagged('Web_Hooks_Exception') do
          logger.info("Received Web_hook response for QB payment_id #{payment_id} but
          db_payment with external incoice_id #{external_invoice_id} is not present. ")
        end
        next
      end

      subscriptions = UserProductVersion.where(payment_id: db_payment.id)
      if db_payment.automated? && (qb_payment.total < db_payment.total)
        raise ExceptionHandler::WebhookError, "Invoice is not fully paid #{db_payment.id}."
      end
      if subscriptions.blank?
        raise ExceptionHandler::WebhookError, "Subscription not found for QuickBooks payment #{db_payment.id}."
      end

      update_data(subscriptions, qb_payment, db_payment) if db_payment.manual?
    end
  end

  def qb_payment_service
    @qb_payment_service ||= Quickbooks::Service::Payment.new(
      access_token: Quickbooks::Payments::Authenticator.new.quickbooks_access_token,
      company_id: QUICKBOOKS_REALM_ID
    )
  end

  def parsed_data
    JSON.parse request_body
  end

  def request_body
    request.body.rewind
    request.body.read
  end

  def web_hooks
    {
      PAYMENT_WEBHOOK_VERIFICATION_TOKEN => 'payment_succcess'
    }
  end

  def update_data(subscriptions, qb_payment, db_payment)
    subscription = subscriptions.first
    user = subscription.user

    ActiveRecord::Base.transaction do
      UserProductVersionService.new.renew_user_product_versions(user_product_version_ids: subscriptions.ids,
                                                                status: 'paid', payment_id: db_payment.id,
                                                                current_expiry: subscription.expiry)

      # payment_method = qb_payment.credit_card_payment.present? ? 'credit_card' : 'cash'
      # user.update_payment_method(payment_method)
    end
  end

  def webhook_exception_notification(exception)
    Rollbar.error(exception, env: request.env)
  end
end
