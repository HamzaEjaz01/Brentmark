# frozen_string_literal: true

class RemoveNullFromDiscountPriceInProducts < ActiveRecord::Migration[6.0]
  def up
    change_column :products, :discount_price, :float, null: true
  end

  def down
    change_column :products, :discount_price, :float, null: false
  end
end
