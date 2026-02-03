class AddUnSubscribeToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :curator_email, :boolean, default: true
    add_column :users, :portal_email, :boolean, default: true
  end
end
