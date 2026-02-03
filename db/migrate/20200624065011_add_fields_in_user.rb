# frozen_string_literal: true

class AddFieldsInUser < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :portal_policy, :boolean, dafault: false
    add_column :users, :accepted_portal_policy_at, :datetime
    add_column :users, :existing_user, :boolean, default: false
  end
end
