# frozen_string_literal: true

class CreateProductLicenses < ActiveRecord::Migration[6.0]
  def change
    create_table :product_licenses do |t|
      t.references :product, index: false
      t.references :user, index: false
      t.references :user_product_version

      t.timestamps
    end

    add_index :product_licenses, %i[user_id product_id], unique: true
  end
end
