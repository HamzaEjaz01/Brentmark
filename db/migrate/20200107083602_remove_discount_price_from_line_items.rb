class RemoveDiscountPriceFromLineItems < ActiveRecord::Migration[6.0]
  def change
    remove_column :line_items, :discount_price, :float
    remove_column :line_items, :sales_price, :float
    remove_column :line_items, :price, :float
  end
end
