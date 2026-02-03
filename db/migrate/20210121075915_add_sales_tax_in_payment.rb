# frozen_string_literal: true

class AddSalesTaxInPayment < ActiveRecord::Migration[6.0]
  def change
    add_column :payments, :sales_tax, :float, default: 0
  end
end
