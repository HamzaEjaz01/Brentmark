class AddEmailOptinToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :email_optin, :boolean, default: false
  end
end
