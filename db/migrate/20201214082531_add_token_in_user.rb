class AddTokenInUser < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :curator_token, :string
    add_column :users, :curator_token_expire_at, :datetime
  end
end
