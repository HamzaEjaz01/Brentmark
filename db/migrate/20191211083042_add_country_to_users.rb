class AddCountryToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :country, :string, null: false, default: User::DEFAULT_COUNTRY
  end
end
