class AddExpiryToUserProductVersions < ActiveRecord::Migration[6.0]
  def change
    add_column :user_product_versions, :expiry, :datetime
  end
end
