class AddsoftDeleteToPayments < ActiveRecord::Migration[6.0]
  def change
  	add_column :payments, :soft_delete, :boolean, default: false
  end
end
