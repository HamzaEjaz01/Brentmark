# frozen_string_literal: true

module UserProductVersionHelper
  def subscription_status(subscription)
    return 'Expired' if subscription.expired?
    return 'Cancelled' if subscription.cancelled?

    case subscription.expiry
    when Time.current..Time.current + 3.days then 'Active (3 Days Expiry)'
    when (Time.current + 3.days)..Time.current + 30.days then 'Active (30 Days Expiry)'
    else
      'Active'
    end
  end

  def bulk_actions_options
    {
      'Cancel Subscriptions' =>
        bulk_update_bpanel_user_product_versions_path(attribute: 'status', value: 'cancelled'),
      'Mark Subscriptions Paid' =>
        bulk_update_bpanel_user_product_versions_path(attribute: 'payment_status', value: 'paid'),
      'Mark Subscriptions Pending' =>
        bulk_update_bpanel_user_product_versions_path(attribute: 'payment_status', value: 'pending'),
      'Renew Subscriptions' =>
        bulk_renew_bpanel_user_product_versions_path,
      'Restore Subscriptions' =>
        bulk_update_bpanel_user_product_versions_path(attribute: 'status', value: 'active')
    }
  end

  def product_version_download_history(subscription)
    grouped_versions = subscription.versions.group_by(&:product_version_number)

    grouped_versions.each do |_, collection|
      version = collection.first

      concat(content_tag(:li, "#{version.product_version_name} - #{version.product_version_number} - #{est_time_format(version.created_at)}"))
    end
  end

  def auto_renew_text(purchased_products)
    count = purchased_products.map(&:autorenew).count(true)
    total_licenses = purchased_products.size

    return 'Auto Renew is turned OFF for all licenses.' if count.zero?
    return 'Auto Renew is turned ON for all licenses.' if count == total_licenses

    "Auto Renew is turned ON for #{content_tag(:span, [count, ' out of ', total_licenses, ' Licenses.'].join, class: 'font-weight-bold')}"
  end

  def all_auto_renew?(purchased_products)
    purchased_products.map(&:autorenew).count(true) == purchased_products.size
  end

  def product_slug(product)
    return ProductVersion.fetch_last_version_of_product(product.id).slug
  end

  def install_app_path(product)
    latest_version = ProductVersion.fetch_last_version_of_product(product.id)

    download_update_dashboard_path(product, latest_version)
  end

  def grouped_subscription_filters
    UserProductVersion::STATUS_FILTERS.collect do |heading, filters|
      [heading, filters.map { |filter| [filter.titleize, filter] }]
    end
  end

  def auto_renew_on?(purchased_products)
    purchased_products.map(&:autorenew).count(true) >= 1
  end

  def show_update_popup_link?(purchased_products)
    count = purchased_products.map(&:autorenew).count(true)
    total_licenses = purchased_products.size

    total_licenses != count && count !=0
  end

  def supported_browser?
    browser.id.to_s.in?(%w[chrome firefox safari edge ie])
  end
end
