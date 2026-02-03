class AddProductVersionIdToLineItems < ActiveRecord::Migration[6.0]
  def change
    add_reference :line_items, :product_version, foreign_key: true
    add_column :line_items, :unit_price, :float
  end
end
