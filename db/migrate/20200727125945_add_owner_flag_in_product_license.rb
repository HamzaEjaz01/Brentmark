# frozen_string_literal: true

class AddOwnerFlagInProductLicense < ActiveRecord::Migration[6.0]
  def change
    add_column :product_licenses, :owner_license, :boolean, default: false
  end
end
