class EncryptUserCard < ActiveRecord::Migration[6.0]
  def change
    add_column :user_cards, :card_last4_ciphertext, :text
    add_column :user_cards, :card_exp_month_ciphertext, :text
    add_column :user_cards, :card_exp_year_ciphertext, :text
    add_column :user_cards, :card_type_ciphertext, :text
    add_column :user_cards, :external_card_id_ciphertext, :text

    add_column :user_cards, :card_last4_bidx, :string
    add_column :user_cards, :card_exp_month_bidx, :string
    add_column :user_cards, :card_exp_year_bidx, :string
    add_column :user_cards, :card_type_bidx, :string
    add_column :user_cards, :external_card_id_bidx, :string
    add_index :user_cards, [:external_card_id_bidx, :user_id], unique: true

    Lockbox.migrate(UserCard)
    BlindIndex.backfill(UserCard)
  end
end
