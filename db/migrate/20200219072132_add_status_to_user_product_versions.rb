class AddStatusToUserProductVersions < ActiveRecord::Migration[6.0]
  def change
    add_column :user_product_versions, :status, :integer, default: 0
  end
end
