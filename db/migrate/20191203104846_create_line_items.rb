# frozen_string_literal: true

class CreateLineItems < ActiveRecord::Migration[6.0]
  def change
    create_table :line_items do |t|
      t.integer :status, default: 0
      t.float :price, null: false
      t.references :user
      t.references :product

      t.timestamps
    end
  end
end
