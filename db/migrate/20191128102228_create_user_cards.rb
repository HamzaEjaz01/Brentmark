class CreateUserCards < ActiveRecord::Migration[6.0]
  def change
    create_table :user_cards do |t|
      t.string :external_card_id
      t.string :card_last4, limit: 4
      t.integer :card_exp_month
      t.integer :card_exp_year
      t.string :card_type

      t.references :user, null: false, foreign_key: true
      t.index [:external_card_id, :user_id], name: "index_user_cards_on_external_card_id_and_user_id", unique: true

      t.timestamps
    end
  end
end
