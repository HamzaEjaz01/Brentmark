class AddThirtyDaysInvoiceSentToUserProductVersions < ActiveRecord::Migration[6.0]
  def change
  	add_column :user_product_versions, :thirty_days_incoice_sent, :boolean, default: false
  end
end
