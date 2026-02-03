class AlterNotificationTypeColumn < ActiveRecord::Migration[6.0]
  def up
    change_column :notifications, :notification_type, :integer, null: false
  end

  def down
    change_column :notifications, :notification_type, :string, null: false
  end
end
