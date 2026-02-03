# frozen_string_literal: true

class CreateProducts < ActiveRecord::Migration[6.0]
  def change
    create_table :products do |t|
      t.string :title, null: false
      t.text :short_description
      t.text :long_description
      t.float :original_price, null: false
      t.float :sales_price
      t.float :discount_price, null: false
      t.datetime :sale_start_date
      t.datetime :sale_end_date
      t.integer :product_type, null: false
      t.integer :status, null: false
      t.string :link
      t.string :external_product_id
      t.string :image
      t.string :slug
      t.references :category
      t.datetime :published_at

      t.timestamps
    end

    add_index :products, :title, unique: true
    add_index :products, :slug, unique: true
  end
end
