class ChangeExpiryToDatetimeInUserProductVersions < ActiveRecord::Migration[6.0]
  def change
    change_column :user_product_versions, :expiry, :datetime
  end
end
