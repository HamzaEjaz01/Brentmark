class RenameExternalProductIdColumnInProducts < ActiveRecord::Migration[6.0]
  def change
    rename_column :products, :external_product_id, :qb_sales_item_id
  end
end
