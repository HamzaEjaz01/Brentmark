# frozen_string_literal: true

class SubscriptionEndedNotifier
  include Sidekiq::Worker

  def perform
    all_user_product_versions =
      UserProductVersion
      .includes(:user, :product)
      .active
      .expired_on(Time.zone.now.yesterday)

    member_versions =
      all_user_product_versions
      .where(products: { product_type: 'membership' }, users: { curator_product_email: true })
      .group_by { |upv| [upv.user_id, upv.expiry] }

    product_versions =
      all_user_product_versions
      .where.not(products: { product_type: 'membership' })
      .where(users: { portal_product_email: true })
      .group_by { |upv| [upv.user_id, upv.expiry] }

    update_and_trigger_email(member_versions)
    update_and_trigger_email(product_versions)
  end

  private

  def update_and_trigger_email(versions)
    versions.each do |collection_info, collection|
      if UserProductVersion.where(id: collection.map(&:id)).update(subscription_ended_notifier: true)
        send_email(collection_info, collection)
      end
    end
  end

  def send_email(collection_info, collection)
    if collection.first.user.credit_card?
      SubscriptionMailer.subscription_ended(collection_info, collection).deliver_later
    else
      SubscriptionMailer.subscription_ended_admin_notifier(collection_info, collection).deliver_later
    end
  end
end
