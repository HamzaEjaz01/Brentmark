# frozen_string_literal: true

class AddMonthlyPriceForMembershipProduct < ActiveRecord::Migration[6.0]
  def change
    add_column :products, :one_month_price, :float
  end
end
