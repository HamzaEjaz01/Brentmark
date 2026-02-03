# frozen_string_literal: true

class AddNewPurchaseInUserProductVersion < ActiveRecord::Migration[6.0]
  def change
    add_column :user_product_versions, :new_purchase, :boolean, default: false
  end
end
