# frozen_string_literal: true

class CreateProductVersionAttachments < ActiveRecord::Migration[6.0]
  def change
    create_table :product_version_attachments do |t|
      t.string :name, null: false
      t.string :attachment, null: false
      t.references :product_version
      t.references :product

      t.timestamps
    end
  end
end
