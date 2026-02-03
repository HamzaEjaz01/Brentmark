# frozen_string_literal: true

class AddAutoBillingInUser < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :auto_billing, :boolean, default: true
  end
end
