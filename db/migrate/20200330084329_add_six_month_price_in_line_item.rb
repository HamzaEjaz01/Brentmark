class AddSixMonthPriceInLineItem < ActiveRecord::Migration[6.0]
  def change
    add_column :line_items, :six_months_price, :float
  end
end
