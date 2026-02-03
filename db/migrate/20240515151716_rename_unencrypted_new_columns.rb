# frozen_string_literal: true

class RenameUnencryptedNewColumns < ActiveRecord::Migration[6.0]
  def change
    rename_column :activities, :unencrypt_user_agent, :user_agent
    rename_column :activities, :unencrypt_clicks_count, :clicks_count

    rename_column :coupon_codes, :unencrypt_discount_value, :discount_value
    rename_column :coupon_codes, :unencrypt_redeem_times, :redeem_times

    rename_column :payments, :unencrypt_order_number, :order_number
    rename_column :payments, :unencrypt_sub_total, :sub_total
    rename_column :payments, :unencrypt_total, :total
    rename_column :payments, :unencrypt_sales_tax, :sales_tax
    rename_column :payments, :unencrypt_soft_delete, :soft_delete

    rename_column :alerts, :unencrypt_title, :title
    rename_column :alerts, :unencrypt_message, :message
    rename_column :alerts, :unencrypt_general, :general

    rename_column :bulletins, :unencrypt_recently_added, :recently_added

    rename_column :categories, :unencrypt_name, :name
    rename_column :categories, :unencrypt_is_active, :is_active

    rename_column :content_types, :unencrypt_title, :title
    rename_column :content_types, :unencrypt_content, :content
    rename_column :content_types, :unencrypt_position, :position

    rename_column :line_items, :unencrypt_quantity, :quantity
    rename_column :line_items, :unencrypt_coupon_discount, :coupon_discount
    rename_column :line_items, :unencrypt_unit_price, :unit_price
    rename_column :line_items, :unencrypt_on_boarding_price, :on_boarding_price

    rename_column :notes, :unencrypt_subject, :subject
    rename_column :notes, :unencrypt_content, :content

    rename_column :notifications, :unencrypt_notify_all_users, :notify_all_users
    rename_column :notifications, :unencrypt_is_active, :is_active

    rename_column :product_licenses, :unencrypt_owner_license, :owner_license

    rename_column :product_versions, :unencrypt_name, :name
    rename_column :product_versions, :unencrypt_version, :version

    rename_column :products, :unencrypt_title, :title
    rename_column :products, :unencrypt_acronym, :acronym
    rename_column :products, :unencrypt_renewal_price, :renewal_price
    rename_column :products, :unencrypt_sales_price, :sales_price
    rename_column :products, :unencrypt_discount_price, :discount_price
    rename_column :products, :unencrypt_on_boarding_price, :on_boarding_price
    rename_column :products, :unencrypt_one_month_price, :one_month_price
    rename_column :products, :unencrypt_link, :link
    rename_column :products, :unencrypt_qb_sales_item_id, :qb_sales_item_id
    rename_column :products, :unencrypt_short_description, :short_description
    rename_column :products, :unencrypt_renewal_expiry, :renewal_expiry
    rename_column :products, :unencrypt_on_boarding_expiry, :on_boarding_expiry
    rename_column :products, :unencrypt_discount_price_quantity, :discount_price_quantity
    rename_column :products, :unencrypt_is_active, :is_active
    rename_column :products, :unencrypt_qb_sales_account_id, :qb_sales_account_id
    rename_column :products, :unencrypt_qb_renewal_account_id, :qb_renewal_account_id
    rename_column :products, :unencrypt_qb_renewal_item_id, :qb_renewal_item_id

    rename_column :signatures, :unencrypt_body, :body
    rename_column :signatures, :unencrypt_footer, :footer
    rename_column :signatures, :unencrypt_title, :title

    rename_column :user_coupon_codes, :unencrypt_redeemed_times, :redeemed_times
  end
end
