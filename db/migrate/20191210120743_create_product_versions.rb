# frozen_string_literal: true

class CreateProductVersions < ActiveRecord::Migration[6.0]
  def change
    create_table :product_versions do |t|
      t.string :name, null: false
      t.string :version, null: false
      t.references :product

      t.timestamps
    end
  end
end
