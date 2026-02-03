# frozen_string_literal: true

class AddAcronymToProduct < ActiveRecord::Migration[6.0]
  def change
    add_column :products, :acronym, :string, null: false
  end
end
