class EncryptContentType < ActiveRecord::Migration[6.0]
  def change
    add_column :content_types, :position_ciphertext, :text
    add_column :content_types, :content_ciphertext, :longtext
    add_column :content_types, :title_ciphertext, :text

    add_column :content_types, :position_bidx, :string
    add_column :content_types, :content_bidx, :string
    add_column :content_types, :title_bidx, :string

    Lockbox.migrate(ContentType)
    BlindIndex.backfill(ContentType)
  end
end
