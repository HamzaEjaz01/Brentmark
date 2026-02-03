class EncryptCategory < ActiveRecord::Migration[6.0]
  def change
    add_column :categories, :is_active_ciphertext, :text
    add_column :categories, :name_ciphertext, :text

    add_column :categories, :is_active_bidx, :string
    add_column :categories, :name_bidx, :string

    add_index :categories, :name_bidx, unique: true

    Lockbox.migrate(Category)
    BlindIndex.backfill(Category)
  end
end
