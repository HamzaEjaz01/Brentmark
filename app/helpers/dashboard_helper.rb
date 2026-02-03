# frozen_string_literal: true

module DashboardHelper
  def show_manage_licenses_btn?(purchased_products)
    expired_count = purchased_products.select(&:expired?).length

    (expired_count.zero? || expired_count != purchased_products.length)
  end

  def show_product_action_btn?(purchased_products)
    purchased_products.map(&:owner_license?).any?(true)
  end

  def show_pay_and_review?(purchased_product)
    purchased_product.pending? && purchased_product.payment.qb_invoice_link.present?
  end

  def onwer_user_product_version(purchased_products)
    purchased_products.select(&:owner_license?).first
  end

  def show_invoice_link_icon?(item)
    item.qb_invoice_link.blank? && item.user_product_versions.pluck(:payment_status).any?('pending')
  end

  def show_licensed_product_action_btn?(user_product_version)
    return true unless user_product_version.pending?

    user_product_version.renewal_reminder_notifier?
  end

  def product_version_download_history_dashboard(subscription)
    last_grouped_version = subscription.versions.group_by(&:product_version_number).to_a.last
    if last_grouped_version.present?
      version = last_grouped_version.last.last
      concat(content_tag(:div, "Version Last Downloaded: #{version.product_version_name} - #{version.product_version_number}, #{est_time_format(version.created_at)}"))
    end
  end
end
