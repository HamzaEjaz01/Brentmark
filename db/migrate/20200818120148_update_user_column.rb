# frozen_string_literal: true

class UpdateUserColumn < ActiveRecord::Migration[6.0]
  def change
    change_column :users, :payment_method, :integer, default: 1
  end
end
