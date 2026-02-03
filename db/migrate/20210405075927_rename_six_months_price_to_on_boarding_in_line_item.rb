class RenameSixMonthsPriceToOnBoardingInLineItem < ActiveRecord::Migration[6.0]
  def change
    rename_column :line_items, :six_months_price, :on_boarding_price
  end
end
