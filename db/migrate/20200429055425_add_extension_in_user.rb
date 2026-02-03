# frozen_string_literal: true

class AddExtensionInUser < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :extension, :string, default: ''
  end
end
