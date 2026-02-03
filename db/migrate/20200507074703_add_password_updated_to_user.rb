# frozen_string_literal: true

class AddPasswordUpdatedToUser < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :updated_password, :boolean, default: false
  end
end
