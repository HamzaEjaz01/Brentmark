class CreateNotificationEmails < ActiveRecord::Migration[6.0]
  def change
    create_table :notification_emails do |t|
      t.string :email_address, default: ''
      t.references :user

      t.timestamps
    end
  end
end
