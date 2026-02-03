class RenamePriceFeildsOfProduct < ActiveRecord::Migration[6.0]
  def change
    rename_column :products, :six_months_price, :on_boarding_price
    rename_column :products, :original_price, :renewal_price
  end
end
