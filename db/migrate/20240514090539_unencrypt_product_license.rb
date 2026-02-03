# frozen_string_literal: true

class UnencryptProductLicense < ActiveRecord::Migration[6.0]
  def change
    add_column :product_licenses, :unencrypt_owner_license, :boolean, default: false
  end
end
