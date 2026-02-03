class EncryptUserData < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :email_ciphertext, :text
    add_column :users, :first_name_ciphertext, :text
    add_column :users, :last_name_ciphertext, :text
    add_column :users, :full_name_ciphertext, :text
    add_column :users, :phone_ciphertext, :text
    add_column :users, :company_name_ciphertext, :text
    add_column :users, :address_line1_ciphertext, :text
    add_column :users, :address_line2_ciphertext, :text
    add_column :users, :city_ciphertext, :text
    add_column :users, :state_ciphertext, :text
    add_column :users, :zip_code_ciphertext, :text
    add_column :users, :country_ciphertext, :text
    add_column :users, :onelogin_id_ciphertext, :text
    add_column :users, :username_ciphertext, :text
    add_column :users, :qb_id_ciphertext, :text
    add_column :users, :customer_id_ciphertext, :text
    add_column :users, :other_payment_method_ciphertext, :text
    add_column :users, :extension_ciphertext, :text
    add_column :users, :curator_token_ciphertext, :text
    add_column :users, :membership_site_password_ciphertext, :text
    add_column :users, :super_admin_ciphertext, :text
    add_column :users, :imported_ciphertext, :text

    # blind index
    add_column :users, :email_bidx, :string
    add_column :users, :first_name_bidx, :string
    add_column :users, :last_name_bidx, :string
    add_column :users, :full_name_bidx, :string
    add_column :users, :phone_bidx, :string
    add_column :users, :company_name_bidx, :string
    add_column :users, :address_line1_bidx, :string
    add_column :users, :address_line2_bidx, :string
    add_column :users, :city_bidx, :string
    add_column :users, :state_bidx, :string
    add_column :users, :zip_code_bidx, :string
    add_column :users, :country_bidx, :string
    add_column :users, :onelogin_id_bidx, :string
    add_column :users, :username_bidx, :string
    add_column :users, :qb_id_bidx, :string
    add_column :users, :customer_id_bidx, :string
    add_column :users, :other_payment_method_bidx, :string
    add_column :users, :extension_bidx, :string
    add_column :users, :curator_token_bidx, :string
    add_column :users, :membership_site_password_bidx, :string
    add_column :users, :super_admin_bidx, :string
    add_column :users, :imported_bidx, :string

    add_index :users, :email_bidx, unique: true
    add_index :users, :username_bidx, unique: true

    # migrate data to encrypted
    Lockbox.migrate(User)
    BlindIndex.backfill(User)
  end
end
