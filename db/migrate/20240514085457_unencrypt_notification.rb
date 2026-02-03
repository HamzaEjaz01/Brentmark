# frozen_string_literal: true

class UnencryptNotification < ActiveRecord::Migration[6.0]
  def change
    change_table :notifications, bulk: true do |t|
      t.boolean :unencrypt_notify_all_users, default: false
      t.boolean :unencrypt_is_active, default: true
    end
  end
end
