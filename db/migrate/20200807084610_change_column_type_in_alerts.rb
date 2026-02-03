class ChangeColumnTypeInAlerts < ActiveRecord::Migration[6.0]
  def up
    change_column :alerts, :message, :longtext
  end

  def down
    change_column :alerts, :message, :text
  end
end
