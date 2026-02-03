class EncryptActivity < ActiveRecord::Migration[6.0]
  def change
    add_column :activities, :ip_address_ciphertext, :text
    add_column :activities, :user_agent_ciphertext, :text
    add_column :activities, :clicks_count_ciphertext, :text

    add_column :activities, :ip_address_bidx, :string
    add_column :activities, :user_agent_bidx, :string
    add_column :activities, :clicks_count_bidx, :string

    Lockbox.migrate(Activity)
    BlindIndex.backfill(Activity)
  end
end
