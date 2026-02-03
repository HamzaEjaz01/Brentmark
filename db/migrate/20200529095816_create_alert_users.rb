class CreateAlertUsers < ActiveRecord::Migration[6.0]
  def change
    create_table :alert_users do |t|
      t.references :alert
      t.references :user
      t.string :status, null: false, default: AlertUser::STATUSES[:un_acknowledged]

      t.timestamps
    end
  end
end
