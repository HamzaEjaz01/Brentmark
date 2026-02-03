class EncryptLineItem < ActiveRecord::Migration[6.0]
  def change
    add_column :line_items, :quantity_ciphertext, :text
    add_column :line_items, :coupon_discount_ciphertext, :text
    add_column :line_items, :unit_price_ciphertext, :text
    add_column :line_items, :on_boarding_price_ciphertext, :text

    add_column :line_items, :quantity_bidx, :string
    add_column :line_items, :coupon_discount_bidx, :string
    add_column :line_items, :unit_price_bidx, :string
    add_column :line_items, :on_boarding_price_bidx, :string

    Lockbox.migrate(LineItem)
    BlindIndex.backfill(LineItem)
  end
end
