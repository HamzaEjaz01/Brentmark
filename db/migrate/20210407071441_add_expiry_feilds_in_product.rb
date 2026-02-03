class AddExpiryFeildsInProduct < ActiveRecord::Migration[6.0]
  def change
    add_column :products, :on_boarding_expiry, :integer
    add_column :products, :renewal_expiry, :integer
  end
end
