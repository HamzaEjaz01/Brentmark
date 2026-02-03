# frozen_string_literal: true

class GenerateQuickbooksInvoicesForRenewal
  include Sidekiq::Worker
  sidekiq_options :retry => false

  def perform
    date = Time.zone.today
    maunal_renew_subscriptions(subscriptions_with_expiry(date.next_day(30)))

    maunal_renew_subscriptions(subscriptions_with_expiry(date.next_day(30), payment_method: :invalid_card))

    maunal_renew_subscriptions(subscriptions_with_expiry(date.next_day(30), payment_method: :valid_card))

    maunal_renew_subscriptions(subscriptions_with_expiry(date.next_day(28)))

    maunal_renew_subscriptions(subscriptions_with_expiry(date.next_day(28), payment_method: :invalid_card))

    maunal_renew_subscriptions(subscriptions_with_expiry(date.next_day(28), payment_method: :valid_card))
  end

  private

  def subscriptions_with_expiry(date, payment_method: :manual)
    today_date = Time.zone.today
    if today_date.next_day(28) == date
      user_product_versions = UserProductVersion
                            .includes(user: :user_card)
                            .active
                            .where('DATE(expiry) = ? ', date)
                            .where.not('DATE(user_product_versions.created_at) = ?', date).where(thirty_days_incoice_sent: false)
      user_product_versions_not_sent = user_product_versions
      not_sent_ids = extract_not_sent_ids(user_product_versions)
      user_product_versions_sent = user_product_versions.where(thirty_days_incoice_sent: true)
      SubscriptionMailer.invoices_summary(0, 0, [], "farzana@creativefaze.com").deliver_later if Rails.env.production?
      SubscriptionMailer.invoices_summary(user_product_versions_sent.count, user_product_versions_not_sent.count, not_sent_ids, "ali@creativefaze.com").deliver_later if Rails.env.production?
      SubscriptionMailer.invoices_summary(user_product_versions_sent.count, user_product_versions_not_sent.count, not_sent_ids, "kyle@creativefaze.com").deliver_later if Rails.env.production?
      @user = User.all
      @user.each do |user|
        if user.payment_method == "credit_card" && !user.user_card.present?
          user.update_payment_method("cash")
        end
      end
    else
      user_product_versions = UserProductVersion
                            .includes(user: :user_card)
                            .active
                            .where('DATE(expiry) = ? ', date)
                            .where.not('DATE(user_product_versions.created_at) = ?', date)
    end
    subscriptions_for(payment_method: payment_method, user_product_versions: user_product_versions)
  end

  def maunal_renew_subscriptions(user_product_versions)
    return if user_product_versions.blank?

    user_product_versions.group_by(&:user_id).each do |_collection_info, subscriptions|
      SendManualInvoiceJob.perform_later(subscriptions)
    end
  end


  def subscriptions_for(payment_method: :manual, user_product_versions: user_product_versions)
    manaul_preference_subs = user_product_versions.where.not(users: { payment_method: 'credit_card' })

    return manaul_preference_subs if payment_method.to_sym == :manual

    user_product_versions = user_product_versions.where(users: { payment_method: 'credit_card' })

    if payment_method.to_sym == :invalid_card
      return user_product_versions.with_card(:invalid)
    elsif payment_method.to_sym == :valid_card
      return user_product_versions.where(autorenew: false).with_card(:valid)
    end

    manaul_preference_subs
  end

  def extract_not_sent_ids(user_product_versions)
    not_sent_ids = []
    user_product_versions.each do |record|
      not_sent_ids << [record.id, record.user.email]
    end
    not_sent_ids
  end
end
