class EncryptNotification < ActiveRecord::Migration[6.0]
  def change
    add_column :notifications, :subject_ciphertext, :text
    add_column :notifications, :notify_all_users_ciphertext, :text
    add_column :notifications, :is_active_ciphertext, :text
    add_column :notifications, :message_ciphertext, :longtext

    add_column :notifications, :subject_bidx, :string
    add_column :notifications, :notify_all_users_bidx, :string
    add_column :notifications, :is_active_bidx, :string
    add_column :notifications, :message_bidx, :string

    Lockbox.migrate(Notification)
    BlindIndex.backfill(Notification)
  end
end
