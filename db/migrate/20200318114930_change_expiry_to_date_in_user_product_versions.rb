class ChangeExpiryToDateInUserProductVersions < ActiveRecord::Migration[6.0]
  def change
    change_column :user_product_versions, :expiry, :date
  end
end
