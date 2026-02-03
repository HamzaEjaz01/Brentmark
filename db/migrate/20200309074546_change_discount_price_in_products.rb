class ChangeDiscountPriceInProducts < ActiveRecord::Migration[6.0]
  def change
    change_column :products, :discount_price_quantity, :integer, default: nil
  end
end
