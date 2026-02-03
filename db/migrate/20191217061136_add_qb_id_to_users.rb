class AddQbIdToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :qb_id, :string
  end
end
