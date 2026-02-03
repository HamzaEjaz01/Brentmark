class AddDiscountPriceToLineItems < ActiveRecord::Migration[6.0]
  def change
    remove_column :line_items, :discount_percent, :float
    add_column :line_items, :discount_price, :float
    add_column :line_items, :sales_price, :float
  end
end
