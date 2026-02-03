class AddQuickbooksInvoiceLinkToPayments < ActiveRecord::Migration[6.0]
  def change
    add_column :payments, :qb_invoice_link, :text
  end
end
