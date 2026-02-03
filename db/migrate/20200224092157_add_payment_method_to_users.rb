class AddPaymentMethodToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :payment_method, :integer, default: 0
    add_column :users, :other_payment_method, :text
    add_column :payments, :status, :integer, default: 0
    add_column :user_product_versions, :payment_status, :integer, default: 0
  end
end
