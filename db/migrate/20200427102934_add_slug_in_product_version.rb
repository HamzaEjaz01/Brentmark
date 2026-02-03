# frozen_string_literal: true

class AddSlugInProductVersion < ActiveRecord::Migration[6.0]
  def change
    add_column :product_versions, :slug, :string
  end
end
