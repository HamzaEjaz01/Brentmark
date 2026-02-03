class CreateBillingInfos < ActiveRecord::Migration[6.0]
  def change
    create_table :billing_infos do |t|
      t.string :address, null: false
      t.string :city, null: false
      t.string :state, null: false
      t.string :zip, null: false
      t.string :country, null: false
      t.references :user, null: false, foreign_key: true
      t.references :user_card, foreign_key: true

      t.timestamps
    end
  end
end
