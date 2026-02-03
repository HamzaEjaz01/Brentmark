class CreatePayments < ActiveRecord::Migration[6.0]
  def change
    create_table :payments do |t|
      t.string :external_invoice_id
      t.string :external_charge_id
      t.float :sub_total
      t.float :total
      t.references :coupon_code
      t.references :cart, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :card_last4

      t.timestamps
    end
  end
end
