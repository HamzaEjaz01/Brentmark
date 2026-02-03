# frozen_string_literal: true

class DeviseCreateUsers < ActiveRecord::Migration[6.0]
  def change
    create_table :users do |t|
      t.string :email, null: false, default: ''
      t.string :encrypted_password, null: false, default: ''
      t.string :reset_password_token

      t.string :first_name, null: false, default: ''
      t.string :last_name, null: false, default: ''
      t.string :phone, null: false, default: ''
      t.string :company_name, null: false, default: ''
      t.string :address_line1, null: false, default: ''
      t.string :address_line2
      t.string :city, null: false, default: ''
      t.string :state, null: false, default: ''
      t.string :zip, null: false, default: ''
      t.integer :role, null: false, default: 0
      t.string :onelogin_id
      t.boolean :super_admin, default: false

      t.datetime :reset_password_sent_at
      t.datetime :remember_created_at

      t.timestamps null: false
    end

    add_index :users, :email, unique: true
    add_index :users, :reset_password_token, unique: true
  end
end
