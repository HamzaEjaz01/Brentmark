class AddProductVersionNameToVersions < ActiveRecord::Migration[6.0]
  def change
    add_column :versions, :product_version_name, :string, default: ''
  end
end
