# frozen_string_literal: true

class CreateNotifications < ActiveRecord::Migration[6.0]
  def change
    create_table :notifications do |t|
      t.string :subject, null: false, index: true
      t.text :message, null: false
      t.boolean :send_email, default: false
      t.boolean :notify_all_users, default: false
      t.boolean :is_active, default: true
      t.datetime :publish_at
      t.string :slug
      t.boolean :sent, default: false

      t.timestamps
    end
  end
end
