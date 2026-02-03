# frozen_string_literal: true

class AddFullNameToUser < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :full_name, :string, default: "", null: false
  end
end
