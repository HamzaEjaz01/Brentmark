# frozen_string_literal: true

class UnencryptActivity < ActiveRecord::Migration[6.0]
  def change
    change_table :activities, bulk: true do |t|
      t.text :unencrypt_user_agent
      t.integer :unencrypt_clicks_count, default: 0
    end
  end
end
