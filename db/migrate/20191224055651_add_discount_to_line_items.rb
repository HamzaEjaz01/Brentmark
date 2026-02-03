class AddDiscountToLineItems < ActiveRecord::Migration[6.0]
  def change
    add_column :line_items, :discount_percent, :float
  end
end
