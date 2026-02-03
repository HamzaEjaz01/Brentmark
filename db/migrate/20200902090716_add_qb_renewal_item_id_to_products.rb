class AddQbRenewalItemIdToProducts < ActiveRecord::Migration[6.0]
  def change
    add_column :products, :qb_renewal_item_id, :string, default: ''
  end
end
