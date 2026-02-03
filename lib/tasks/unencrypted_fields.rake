# frozen_string_literal: true

# lib/tasks/update_encrypted_fields.rake

namespace :unencrypted_fields do
  desc 'Update encrypted fields'
  task update_fields: :environment do
    ActiveRecord::Base.transaction do
      update_activities
      update_coupon_codes
      update_payments
      update_alerts
      update_bulletins
      update_categories
      update_content_types
      update_line_items
      update_notes
      update_notifications
      update_product_licenses
      update_product_versions
      update_products
      update_signatures
      update_user_coupon_codes
    end
  end

  def update_activities
    Activity.find_each do |activity|
      activity.assign_attributes(unencrypt_user_agent: activity.user_agent) if activity.user_agent.present?
      activity.assign_attributes(unencrypt_clicks_count: activity.clicks_count) if activity.clicks_count.present?
      activity.save(validate: false)
    end
  end

  def update_coupon_codes
    CouponCode.find_each do |coupon_code|
      if coupon_code.discount_value.present?
        coupon_code.assign_attributes(unencrypt_discount_value: coupon_code.discount_value)
      end
      coupon_code.assign_attributes(unencrypt_redeem_times: coupon_code.redeem_times) if coupon_code.redeem_times.present?
      coupon_code.save(validate: false)
    end
  end

  def update_payments
    Payment.find_each do |payment|
      updates = {}
      updates[:unencrypt_order_number] = payment.order_number if payment.order_number.present?
      updates[:unencrypt_sub_total] = payment.sub_total if payment.sub_total.present?
      updates[:unencrypt_total] = payment.total if payment.total.present?
      updates[:unencrypt_sales_tax] = payment.sales_tax if payment.sales_tax.present?
      updates[:unencrypt_soft_delete] = payment.soft_delete if payment.soft_delete.present?
      payment.assign_attributes(updates) unless updates.empty?
      payment.save(validate: false)
    end
  end

  def update_alerts
    Alert.find_each do |alert|
      updates = {}
      updates[:unencrypt_title] = alert.title if alert.title.present?
      updates[:unencrypt_message] = alert.message if alert.message.present?
      updates[:unencrypt_general] = alert.general if alert.general.present?
      alert.assign_attributes(updates) unless updates.empty?
      alert.save(validate: false)
    end
  end

  def update_bulletins
    Bulletin.find_each do |bulletin|
      bulletin.assign_attributes(unencrypt_recently_added: bulletin.recently_added) if bulletin.recently_added.present?
      bulletin.save(validate: false)
    end
  end

  def update_categories
    Category.find_each do |category|
      updates = {}
      updates[:unencrypt_name] = category.name if category.name.present?
      updates[:unencrypt_is_active] = category.is_active if category.is_active.present?
      category.assign_attributes(updates) unless updates.empty?
      category.save(validate: false)
    end
  end

  def update_content_types
    ContentType.find_each do |content_type|
      updates = {}
      updates[:unencrypt_title] = content_type.title if content_type.title.present?
      updates[:unencrypt_content] = content_type.content if content_type.content.present?
      updates[:unencrypt_position] = content_type.position if content_type.position.present?
      content_type.assign_attributes(updates) unless updates.empty?
      content_type.save(validate: false)
    end
  end

  def update_line_items
    LineItem.find_each do |line_item|
      updates = {}
      updates[:unencrypt_quantity] = line_item.quantity if line_item.quantity.present?
      updates[:unencrypt_coupon_discount] = line_item.coupon_discount if line_item.coupon_discount.present?
      updates[:unencrypt_unit_price] = line_item.unit_price if line_item.unit_price.present?
      updates[:unencrypt_on_boarding_price] = line_item.on_boarding_price if line_item.on_boarding_price.present?
      line_item.assign_attributes(updates) unless updates.empty?
      line_item.save(validate: false)
    end
  end

  def update_notes
    Note.find_each do |note|
      updates = {}
      updates[:unencrypt_subject] = note.subject if note.subject.present?
      updates[:unencrypt_content] = note.content if note.content.present?
      note.assign_attributes(updates) unless updates.empty?
      note.save(validate: false)
    end
  end

  def update_notifications
    Notification.find_each do |notification|
      updates = {}
      if notification.notify_all_users.present?
        updates[:unencrypt_notify_all_users] =
          notification.notify_all_users
      end
      updates[:unencrypt_is_active] = notification.is_active if notification.is_active.present?
      notification.assign_attributes(updates) unless updates.empty?
      notification.save(validate: false)
    end
  end

  def update_product_licenses
    ProductLicense.find_each do |product_license|
      if product_license.owner_license.present?
        product_license.assign_attributes(unencrypt_owner_license: product_license.owner_license)
        product_license.save(validate: false)
      end
    end
  end

  def update_product_versions
    ProductVersion.find_each do |product_version|
      updates = {}
      updates[:unencrypt_name] = product_version.name if product_version.name.present?
      updates[:unencrypt_version] = product_version.version if product_version.version.present?
      product_version.assign_attributes(updates) unless updates.empty?
      product_version.save(validate: false)
    end
  end

  def update_products
    Product.find_each do |product|
      updates = {}
      updates[:unencrypt_title] = product.title if product.title.present?
      updates[:unencrypt_acronym] = product.acronym if product.acronym.present?
      updates[:unencrypt_renewal_price] = product.renewal_price if product.renewal_price.present?
      updates[:unencrypt_sales_price] = product.sales_price if product.sales_price.present?
      updates[:unencrypt_discount_price] = product.discount_price if product.discount_price.present?
      updates[:unencrypt_on_boarding_price] = product.on_boarding_price if product.on_boarding_price.present?
      updates[:unencrypt_one_month_price] = product.one_month_price if product.one_month_price.present?
      updates[:unencrypt_link] = product.link if product.link.present?
      if product.unencrypt_qb_sales_item_id.present?
        updates[:unencrypt_qb_sales_item_id] =
          product.unencrypt_qb_sales_item_id
      end
      updates[:unencrypt_short_description] = product.short_description if product.short_description.present?
      updates[:unencrypt_renewal_expiry] = product.renewal_expiry if product.renewal_expiry.present?
      updates[:unencrypt_on_boarding_expiry] = product.on_boarding_expiry if product.on_boarding_expiry.present?
      updates[:unencrypt_discount_price_quantity] = product.discount_price if product.discount_price.present?
      updates[:unencrypt_is_active] = product.is_active if product.is_active.present?
      if product.unencrypt_qb_sales_account_id.present?
        updates[:unencrypt_qb_sales_account_id] =
          product.unencrypt_qb_sales_account_id
      end
      if product.unencrypt_qb_renewal_account_id.present?
        updates[:unencrypt_qb_renewal_account_id] =
          product.unencrypt_qb_renewal_account_id
      end
      if product.unencrypt_qb_renewal_item_id.present?
        updates[:unencrypt_qb_renewal_item_id] =
          product.unencrypt_qb_renewal_item_id
      end
      product.assign_attributes(updates) unless updates.empty?
      product.save(validate: false)
    end
  end

  def update_signatures
    Signature.find_each do |signature|
      updates = {}
      updates[:unencrypt_body] = signature.body if signature.body.present?
      updates[:unencrypt_footer] = signature.footer if signature.footer.present?
      updates[:unencrypt_title] = signature.title if signature.title.present?
      signature.assign_attributes(updates) unless updates.empty?
      signature.save(validate: false)
    end
  end

  def update_user_coupon_codes
    UserCouponCode.find_each do |user_code|
      user_code.assign_attributes(unencrypt_redeemed_times: user_code.redeemed_times) if user_code.redeemed_times.present?
      user_code.save(validate: false)
    end
  end
end
