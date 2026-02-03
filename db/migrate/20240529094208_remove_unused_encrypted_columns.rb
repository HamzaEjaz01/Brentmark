class RemoveUnusedEncryptedColumns < ActiveRecord::Migration[6.0]
  def change
    remove_column :activities, :user_agent_ciphertext
    remove_column :activities, :clicks_count_ciphertext
    remove_column :activities, :user_agent_bidx
    remove_column :activities, :clicks_count_bidx

    remove_column :coupon_codes, :discount_value_ciphertext
    remove_column :coupon_codes, :redeem_times_ciphertext
    remove_column :coupon_codes, :discount_value_bidx
    remove_column :coupon_codes, :redeem_times_bidx

    remove_column :payments, :order_number_ciphertext
    remove_column :payments, :sub_total_ciphertext
    remove_column :payments, :total_ciphertext
    remove_column :payments, :sales_tax_ciphertext
    remove_column :payments, :soft_delete_ciphertext
    remove_column :payments, :order_number_bidx
    remove_column :payments, :sub_total_bidx
    remove_column :payments, :total_bidx
    remove_column :payments, :sales_tax_bidx
    remove_column :payments, :soft_delete_bidx

    remove_column :alerts, :title_ciphertext
    remove_column :alerts, :message_ciphertext
    remove_column :alerts, :general_ciphertext
    remove_column :alerts, :title_bidx
    remove_column :alerts, :message_bidx
    remove_column :alerts, :general_bidx

    remove_column :bulletins, :recently_added_ciphertext
    remove_column :bulletins, :recently_added_bidx

    remove_column :categories, :name_ciphertext
    remove_column :categories, :is_active_ciphertext
    remove_column :categories, :name_bidx
    remove_column :categories, :is_active_bidx

    remove_column :content_types, :title_ciphertext
    remove_column :content_types, :content_ciphertext
    remove_column :content_types, :position_ciphertext
    remove_column :content_types, :title_bidx
    remove_column :content_types, :content_bidx
    remove_column :content_types, :position_bidx

    remove_column :line_items, :quantity_ciphertext
    remove_column :line_items, :coupon_discount_ciphertext
    remove_column :line_items, :unit_price_ciphertext
    remove_column :line_items, :on_boarding_price_ciphertext
    remove_column :line_items, :quantity_bidx
    remove_column :line_items, :coupon_discount_bidx
    remove_column :line_items, :unit_price_bidx
    remove_column :line_items, :on_boarding_price_bidx

    remove_column :notes, :subject_ciphertext
    remove_column :notes, :content_ciphertext
    remove_column :notes, :subject_bidx
    remove_column :notes, :content_bidx

    remove_column :notifications, :notify_all_users_ciphertext
    remove_column :notifications, :is_active_ciphertext
    remove_column :notifications, :notify_all_users_bidx
    remove_column :notifications, :is_active_bidx

    remove_column :product_licenses, :owner_license_ciphertext
    remove_column :product_licenses, :owner_license_bidx

    remove_column :product_versions, :name_ciphertext
    remove_column :product_versions, :version_ciphertext
    remove_column :product_versions, :name_bidx
    remove_column :product_versions, :version_bidx

    remove_column :products, :title_ciphertext
    remove_column :products, :acronym_ciphertext
    remove_column :products, :renewal_price_ciphertext
    remove_column :products, :sales_price_ciphertext
    remove_column :products, :discount_price_ciphertext
    remove_column :products, :on_boarding_price_ciphertext
    remove_column :products, :one_month_price_ciphertext
    remove_column :products, :link_ciphertext
    remove_column :products, :qb_sales_item_id_ciphertext
    remove_column :products, :short_description_ciphertext
    remove_column :products, :renewal_expiry_ciphertext
    remove_column :products, :on_boarding_expiry_ciphertext
    remove_column :products, :discount_price_quantity_ciphertext
    remove_column :products, :is_active_ciphertext
    remove_column :products, :qb_sales_account_id_ciphertext
    remove_column :products, :qb_renewal_account_id_ciphertext
    remove_column :products, :qb_renewal_item_id_ciphertext
    remove_column :products, :title_bidx
    remove_column :products, :acronym_bidx
    remove_column :products, :renewal_price_bidx
    remove_column :products, :sales_price_bidx
    remove_column :products, :discount_price_bidx
    remove_column :products, :on_boarding_price_bidx
    remove_column :products, :one_month_price_bidx
    remove_column :products, :link_bidx
    remove_column :products, :qb_sales_item_id_bidx
    remove_column :products, :short_description_bidx
    remove_column :products, :renewal_expiry_bidx
    remove_column :products, :on_boarding_expiry_bidx
    remove_column :products, :discount_price_quantity_bidx
    remove_column :products, :is_active_bidx
    remove_column :products, :qb_sales_account_id_bidx
    remove_column :products, :qb_renewal_account_id_bidx
    remove_column :products, :qb_renewal_item_id_bidx

    remove_column :signatures, :body_ciphertext
    remove_column :signatures, :footer_ciphertext
    remove_column :signatures, :title_ciphertext
    remove_column :signatures, :body_bidx
    remove_column :signatures, :footer_bidx
    remove_column :signatures, :title_bidx

    remove_column :user_coupon_codes, :redeemed_times_ciphertext
    remove_column :user_coupon_codes, :redeemed_times_bidx

    add_index :products, :title, unique: true
    add_index :categories, :name, unique: true
  end
end
