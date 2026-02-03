class AddOrderNumberToPayments < ActiveRecord::Migration[6.0]
  def change
    add_column :payments, :order_number, :string
  end
end
