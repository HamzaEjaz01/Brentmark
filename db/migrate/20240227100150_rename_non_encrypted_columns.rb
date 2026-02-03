class RenameNonEncryptedColumns < ActiveRecord::Migration[6.0]
  def change
    # rename old columns => not deleting yet. To test everything working fine.
    rename_column :users, :email, :email_old
    rename_column :users, :first_name,  :first_name_old
    rename_column :users, :last_name, :last_name_old
    rename_column :users, :full_name, :full_name_old
    rename_column :users, :phone, :phone_old
    rename_column :users, :company_name, :company_name_old
    rename_column :users, :address_line1, :address_line1_old
    rename_column :users, :address_line2, :address_line2_old
    rename_column :users, :city, :city_old
    rename_column :users, :state, :state_old
    rename_column :users, :zip_code, :zip_code_old
    rename_column :users, :country, :country_old
    rename_column :users, :onelogin_id, :onelogin_id_old
    rename_column :users, :username, :username_old
    rename_column :users, :qb_id, :qb_id_old
    rename_column :users, :customer_id, :customer_id_old
    rename_column :users, :other_payment_method, :other_payment_method_old
    rename_column :users, :extension, :extension_old
    rename_column :users, :curator_token, :curator_token_old
    rename_column :users, :membership_site_password, :membership_site_password_old
    rename_column :users, :super_admin, :super_admin_old
    rename_column :users, :imported, :imported_old

    rename_column :user_product_versions, :license, :license_old
    change_column_null :user_product_versions, :license_old, true

    rename_column :user_coupon_codes, :redeemed_times, :redeem_times_old

    rename_column :user_cards, :card_last4, :card_last4_old
    rename_column :user_cards, :card_exp_month, :card_exp_month_old
    rename_column :user_cards, :card_exp_year, :card_exp_year_old
    rename_column :user_cards, :card_type, :card_type_old
    rename_column :user_cards, :external_card_id, :external_card_id_old

    rename_column :signatures, :body, :body_old
    change_column_null :signatures, :body_old, true
    rename_column :signatures, :footer, :footer_old
    rename_column :signatures, :title, :title_old

    rename_column :qb_credentials, :access_token, :access_token_old
    rename_column :qb_credentials, :refresh_token, :refresh_token_old

    rename_column :products, :acronym, :acronym_old
    change_column_null :products, :acronym_old, true
    rename_column :products, :title, :title_old
    change_column_null :products, :title_old, true
    rename_column :products, :renewal_price, :renewal_price_old
    change_column_null :products, :renewal_price_old, true
    rename_column :products, :sales_price, :sales_price_old
    rename_column :products, :discount_price, :discount_price_old
    rename_column :products, :on_boarding_price, :on_boarding_price_old
    rename_column :products, :one_month_price, :one_month_price_old
    rename_column :products, :link, :link_old
    rename_column :products, :qb_sales_item_id, :qb_sales_item_id_old
    rename_column :products, :qb_sales_account_id, :qb_sales_account_id_old
    rename_column :products, :qb_renewal_account_id, :qb_renewal_account_id_old
    rename_column :products, :qb_renewal_item_id, :qb_renewal_item_id_old
    rename_column :products, :short_description, :short_description_old
    rename_column :products, :renewal_expiry, :renewal_expiry_old
    rename_column :products, :on_boarding_expiry, :on_boarding_expiry_old
    rename_column :products, :discount_price_quantity, :discount_price_quantity_old
    rename_column :products, :is_active, :is_active_old

    rename_column :product_versions, :name, :name_old
    change_column_null :product_versions, :name_old, true
    rename_column :product_versions, :version, :version_old
    change_column_null :product_versions, :version_old, true

    rename_column :product_licenses, :owner_license, :owner_license_old

    rename_column :payments, :external_invoice_id, :external_invoice_id_old
    rename_column :payments,  :external_charge_id, :external_charge_id_old
    rename_column :payments, :card_last4, :card_last4_old
    rename_column :payments, :order_number, :order_number_old
    rename_column :payments, :sub_total, :sub_total_old
    rename_column :payments, :total, :total_old
    rename_column :payments, :sales_tax, :sales_tax_old
    rename_column :payments, :soft_delete, :soft_delete_old
    rename_column :payments, :qb_invoice_link, :qb_invoice_link_old

    rename_column :notifications, :subject, :subject_old
    change_column_null :notifications, :subject_old, true
    rename_column :notifications, :notify_all_users, :notify_all_users_old
    rename_column :notifications, :is_active, :is_active_old
    rename_column :notifications, :message, :message_old
    change_column_null :notifications, :message_old, true

    rename_column :notification_emails, :email_address, :email_address_old

    rename_column :notes, :subject, :subject_old
    rename_column :notes, :content, :content_old

    rename_column :line_items, :quantity, :quantity_old
    rename_column :line_items, :coupon_discount, :coupon_discount_old
    rename_column :line_items, :unit_price, :unit_price_old
    rename_column :line_items, :on_boarding_price, :on_boarding_price_old

    rename_column :coupon_codes, :discount_value, :discount_value_old
    rename_column :coupon_codes, :redeem_times, :redeem_times_old
    rename_column :coupon_codes, :code, :code_old
    change_column_null :coupon_codes, :code_old, true

    rename_column :content_types, :position, :position_old
    rename_column :content_types, :content, :content_old
    rename_column :content_types, :title, :title_old

    rename_column :categories, :is_active, :is_active_old
    rename_column :categories, :name, :name_old
    change_column_null :categories, :name_old, true

    rename_column :bulletins, :recently_added, :recently_added_old

    rename_column :billing_infos, :address, :address_old
    rename_column :billing_infos, :city, :city_old
    rename_column :billing_infos, :state, :state_old
    rename_column :billing_infos, :zip_code, :zip_code_old
    rename_column :billing_infos, :country, :country_old

    rename_column :alerts, :title, :title_old
    change_column_null :alerts, :title_old, true
    rename_column :alerts, :message, :message_old
    rename_column :alerts, :general, :general_old

    rename_column :activities, :ip_address, :ip_address_old
    rename_column :activities, :user_agent, :user_agent_old
    rename_column :activities, :clicks_count, :clicks_count_old
  end
end
