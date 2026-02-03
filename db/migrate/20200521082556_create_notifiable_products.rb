# frozen_string_literal: true

class CreateNotifiableProducts < ActiveRecord::Migration[6.0]
  def change
    create_table :notifiable_products do |t|
      t.references :notifiable, polymorphic: true
      t.references :product

      t.timestamps
    end
  end
end
