class ChangeColumnTypeInNotifications < ActiveRecord::Migration[6.0]
  def up
    change_column :notifications, :message, :longtext
  end

  def down
    change_column :notifications, :message, :text
  end
end
