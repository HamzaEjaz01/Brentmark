
# frozen_string_literal: true

class CreateProductAttachments < ActiveRecord::Migration[6.0]
  def change
    create_table :product_attachments do |t|
      t.string :attachment, null: false
      t.references :product

      t.timestamps
    end
  end
end
