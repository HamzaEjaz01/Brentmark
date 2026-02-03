class CreateAlerts < ActiveRecord::Migration[6.0]
  def change
    create_table :alerts do |t|
      t.string :title, null: false
      t.text :message
      t.boolean :general, default: true
      t.string :status, null: false, default: Alert::STATUSES[:active]
      t.datetime :publish_at

      t.timestamps
    end
  end
end
