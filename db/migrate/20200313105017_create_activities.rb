class CreateActivities < ActiveRecord::Migration[6.0]
  def change
    create_table :activities do |t|
      t.string :ip_address
      t.text :user_agent
      t.references :user
      t.references :loggable, polymorphic: true

      t.timestamps
    end
  end
end
