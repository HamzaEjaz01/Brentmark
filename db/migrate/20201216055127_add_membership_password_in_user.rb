# frozen_string_literal: true

class AddMembershipPasswordInUser < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :membership_site_password, :text
  end
end
