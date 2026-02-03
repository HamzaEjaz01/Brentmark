class AddColumnsToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :email_sent, :boolean, default: false
    add_column :users, :sign_in, :boolean, default: false
  end
end
