# frozen_string_literal: true

class SubscriptionMailer < ApplicationMailer
  include ActionView::Helpers::TextHelper
  add_template_helper(ApplicationHelper)

  def renewal_error(user, product)
    @user = user
    @product = product

    mail to: user.email,
         subject: build_subject('Your Financial Software | Brentmark encountered a problem while auto renewal of subscription')
  end

  def product_licenses_renewed(user_product_versions)
    user_product_version = user_product_versions.first

    @user = user_product_version.user
    @product = user_product_version.product
    payment = user_product_version.payment
    @user_product_versions = user_product_versions

    attachments['Invoice.pdf'] = invoice_service.download_invoice_pdf(invoice_id: payment.external_invoice_id)
    mail to: @user.email, subject: build_subject('Your Brentmark Product Subscription(s) Renewed')
  end

  def renewal_reminder(user_product_version_ids, days)
    user_product_versions =  UserProductVersion.where(id: user_product_version_ids)
    @upvs_with_auto_on_titles = user_product_versions.includes(:product).where(autorenew: true).map(&:product).pluck(:title).uniq
    @upvs_with_auto_off_titles = user_product_versions.includes(:product).where(autorenew: false).map(&:product).pluck(:title).uniq

    @user = user_product_versions.first.user
    @days = days

    subject = 'Brentmark Product Renewal Reminder'
    subject += ' - 3 DAYS REMAINING' if @days == 3
    emails = ["ali@creativefaze.com"]
    emails.push(@user.email)
    mail to: emails, subject: subject
  end

  def renewal_reminder_after_expiry(user_product_version_ids, days)
    user_product_versions =  UserProductVersion.where(id: user_product_version_ids)

    @user = user_product_versions.first.user

    subject = 'Second Notice: Update Your Account to Remain in Good Standing' if days == 30
    emails = ["ali@creativefaze.com"]
    emails.push(@user.email)
    mail to: emails, subject: subject
  end

  def subscription_ended(collection_info, collection)
    @user = User.find(collection_info.first)
    @collection = collection

    mail to: @user.email, subject: build_subject('Your Brentmark Subscription Has Expired')
  end

  # TODO: Need to update mail to for this method.
  def new_sale_notification(payment)
    @payment = payment
    @products = Product.payment_wise_products(@payment)

    if @payment.external_invoice_id.present?
      attachments['Invoice.pdf'] = invoice_service.download_invoice_pdf(invoice_id: @payment.external_invoice_id)
    end

    mail to: ADMIN_NOTIFICATION_EMAILS.split(','), subject: build_subject('New Sale is Made')
  end

  # TODO: Need to update mail to for this method.
  def error_notification(user_product_version, error_message)
    @user_product_version = user_product_version
    @user = user_product_version.user
    @product = user_product_version.product
    @error_message = error_message
    mail to: %w{ali@creativefaze.com, waleed@creativefaze.com}, subject: "Problem occurred during Subscription Renewal!"
  end

  def manual_subscription_notification(user, payment)
    @user = user
    @payment = payment

    mail to: user.email, subject: build_subject('New purchase notification')
  end


  def manual_renew_notification(payment)
    @payment = payment
    @products = Product.payment_wise_products(@payment)

    mail to: ADMIN_NOTIFICATION_EMAILS.split(','), subject: build_subject('New Renew is Made')
  end

  def subscription_ended_admin_notifier(collection_info, collection)
    @user = User.find(collection_info.first)
    @collection = collection

    mail to: ADMIN_NOTIFICATION_EMAILS.split(','), subject: build_subject('Expired Subscriptions')
  end

  def manual_renewal_reminder(user_product_versions)
    @product_titles = user_product_versions.map(&:product).pluck(:title).uniq
    @user = user_product_versions.first.user

    subject = 'Brentmark Product Renewal Reminder - 3 DAYS REMAINING'

    mail to: @user.email, subject: subject
  end

  def invoices_summary(actual_invoices, not_sent_invoices, not_sent_ids, email)
    @sent_invoices = actual_invoices
    @not_sent_invoices = not_sent_invoices
    @not_sent_ids = not_sent_ids
    @email = email
    mail to: @email, subject: "Invoices Summary"
  end

  private

  def invoice_service
    @invoice_service ||= Quickbooks::Payments::Invoice.new
  end
end
