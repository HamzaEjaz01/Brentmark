class AddProductVersionNumberToVersions < ActiveRecord::Migration[6.0]
  def change
    add_column :versions, :product_version_number, :string, default: ''
  end
end
