class RemoveNonEncryptedColumns < ActiveRecord::Migration[6.0]
  def change
    # tested everything, working fine. Now delete the renamed, non-enecrypted columns
    remove_column :users, :email_old
    remove_column :users, :first_name_old
    remove_column :users, :last_name_old
    remove_column :users, :full_name_old
    remove_column :users, :phone_old
    remove_column :users, :company_name_old
    remove_column :users, :address_line1_old
    remove_column :users, :address_line2_old
    remove_column :users, :city_old
    remove_column :users, :state_old
    remove_column :users, :zip_code_old
    remove_column :users, :country_old
    remove_column :users, :onelogin_id_old
    remove_column :users, :username_old
    remove_column :users, :qb_id_old
    remove_column :users, :customer_id_old
    remove_column :users, :other_payment_method_old
    remove_column :users, :extension_old
    remove_column :users, :curator_token_old
    remove_column :users, :membership_site_password_old
    remove_column :users, :super_admin_old
    remove_column :users, :imported_old

    remove_column :user_product_versions, :license_old

    remove_column :user_coupon_codes, :redeem_times_old

    remove_column :user_cards, :card_last4_old
    remove_column :user_cards, :card_exp_month_old
    remove_column :user_cards, :card_exp_year_old
    remove_column :user_cards, :card_type_old
    remove_column :user_cards, :external_card_id_old
    remove_index :user_cards, name: "index_user_cards_on_external_card_id_old_and_user_id"

    remove_column :signatures, :body_old
    remove_column :signatures, :footer_old
    remove_column :signatures, :title_old

    remove_column :qb_credentials, :access_token_old
    remove_column :qb_credentials, :refresh_token_old

    remove_column :products, :acronym_old
    remove_column :products, :title_old
    remove_column :products, :renewal_price_old
    remove_column :products, :sales_price_old
    remove_column :products, :discount_price_old
    remove_column :products, :on_boarding_price_old
    remove_column :products, :one_month_price_old
    remove_column :products, :link_old
    remove_column :products, :qb_sales_item_id_old
    remove_column :products, :qb_sales_account_id_old
    remove_column :products, :qb_renewal_account_id_old
    remove_column :products, :qb_renewal_item_id_old
    remove_column :products, :short_description_old
    remove_column :products, :renewal_expiry_old
    remove_column :products, :on_boarding_expiry_old
    remove_column :products, :discount_price_quantity_old
    remove_column :products, :is_active_old

    remove_column :product_versions, :name_old
    remove_column :product_versions, :version_old

    remove_column :product_licenses, :owner_license_old

    remove_column :payments, :external_invoice_id_old
    remove_column :payments, :external_charge_id_old
    remove_column :payments, :card_last4_old
    remove_column :payments, :order_number_old
    remove_column :payments, :sub_total_old
    remove_column :payments, :total_old
    remove_column :payments, :sales_tax_old
    remove_column :payments, :soft_delete_old
    remove_column :payments, :qb_invoice_link_old

    remove_column :notifications, :subject_old
    remove_column :notifications, :notify_all_users_old
    remove_column :notifications, :is_active_old
    remove_column :notifications, :message_old

    remove_column :notification_emails, :email_address_old

    remove_column :notes, :subject_old
    remove_column :notes, :content_old

    remove_column :line_items, :quantity_old
    remove_column :line_items, :coupon_discount_old
    remove_column :line_items, :unit_price_old
    remove_column :line_items, :on_boarding_price_old

    remove_column :coupon_codes, :discount_value_old
    remove_column :coupon_codes, :redeem_times_old
    remove_column :coupon_codes, :code_old

    remove_column :content_types, :position_old
    remove_column :content_types, :content_old
    remove_column :content_types, :title_old

    remove_column :categories, :is_active_old
    remove_column :categories, :name_old

    remove_column :bulletins, :recently_added_old

    remove_column :billing_infos, :address_old
    remove_column :billing_infos, :city_old
    remove_column :billing_infos, :state_old
    remove_column :billing_infos, :zip_code_old
    remove_column :billing_infos, :country_old

    remove_column :alerts, :title_old
    remove_column :alerts, :message_old
    remove_column :alerts, :general_old

    remove_column :activities, :ip_address_old
    remove_column :activities, :user_agent_old
    remove_column :activities, :clicks_count_old
  end
end
