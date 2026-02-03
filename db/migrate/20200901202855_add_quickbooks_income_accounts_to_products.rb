class AddQuickbooksIncomeAccountsToProducts < ActiveRecord::Migration[6.0]
  def change
    add_column :products, :qb_sales_account_id, :string, default: ''
    add_column :products, :qb_renewal_account_id, :string, default: ''
  end
end
