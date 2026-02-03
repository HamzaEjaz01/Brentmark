# frozen_string_literal: true

class RemoveDescriptionsFromProduct < ActiveRecord::Migration[6.0]
  def change
    remove_column :products, :short_description, :string
    remove_column :products, :long_description, :string
  end
end
