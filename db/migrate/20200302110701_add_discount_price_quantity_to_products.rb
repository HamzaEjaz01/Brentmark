class AddDiscountPriceQuantityToProducts < ActiveRecord::Migration[6.0]
  def change
    add_column :products, :discount_price_quantity, :integer, default: 0
  end
end
