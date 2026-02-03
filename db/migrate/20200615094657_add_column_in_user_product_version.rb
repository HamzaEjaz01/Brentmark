class AddColumnInUserProductVersion < ActiveRecord::Migration[6.0]
  def change
    add_column :user_product_versions, :show_install_update, :boolean, default: false
  end
end
