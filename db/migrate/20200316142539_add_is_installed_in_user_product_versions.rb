class AddIsInstalledInUserProductVersions < ActiveRecord::Migration[6.0]
  def change
    add_column :user_product_versions, :is_installed, :boolean, default: false
  end
end
