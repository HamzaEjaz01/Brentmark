class EncryptNotificationEmail < ActiveRecord::Migration[6.0]
  def change
    add_column :notification_emails, :email_address_ciphertext, :text

    add_column :notification_emails, :email_address_bidx, :string

    Lockbox.migrate(NotificationEmail)
    BlindIndex.backfill(NotificationEmail)
  end
end
