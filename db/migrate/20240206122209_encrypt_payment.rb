class EncryptPayment < ActiveRecord::Migration[6.0]
  def change
    add_column :payments, :external_invoice_id_ciphertext, :text
    add_column :payments, :external_charge_id_ciphertext, :text
    add_column :payments, :card_last4_ciphertext, :text
    add_column :payments, :order_number_ciphertext, :text
    add_column :payments, :sub_total_ciphertext, :text
    add_column :payments, :total_ciphertext, :text
    add_column :payments, :sales_tax_ciphertext, :text
    add_column :payments, :soft_delete_ciphertext, :text
    add_column :payments, :qb_invoice_link_ciphertext, :text

    add_column :payments, :external_invoice_id_bidx, :string
    add_column :payments, :external_charge_id_bidx, :string
    add_column :payments, :card_last4_bidx, :string
    add_column :payments, :order_number_bidx, :string
    add_column :payments, :sub_total_bidx, :string
    add_column :payments, :total_bidx, :string
    add_column :payments, :sales_tax_bidx, :string
    add_column :payments, :soft_delete_bidx, :string
    add_column :payments, :qb_invoice_link_bidx, :string

    Lockbox.migrate(Payment)
    BlindIndex.backfill(Payment)
  end
end
