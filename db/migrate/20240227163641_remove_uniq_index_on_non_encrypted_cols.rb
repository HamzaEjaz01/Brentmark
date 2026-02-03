class RemoveUniqIndexOnNonEncryptedCols < ActiveRecord::Migration[6.0]
  def change
    remove_index :users, name: "index_users_on_email_old"
    remove_index :users, name: "index_users_on_username_old"

    remove_index :products, name: "index_products_on_title_old"

    remove_index :categories, name: "index_categories_on_name_old"
  end

  def down
    add_index :users, :email_old, unique: true
    add_index :users, :username_old, unique: true

    add_index :products, :title_old, unique: true

    add_index :categories, :name_old, unique: true
  end
end
