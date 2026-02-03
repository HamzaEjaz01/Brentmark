# frozen_string_literal: true

class AddSixMonthsPriceInProduct < ActiveRecord::Migration[6.0]
  def change
    add_column :products, :six_months_price, :float
  end
end
