# frozen_string_literal: true

class CreateBulletins < ActiveRecord::Migration[6.0]
  def change
    create_table :bulletins do |t|
      t.references :user_notifiable, polymorphic: true
      t.references :user
      t.string :status, null: false, default: Bulletin::STATUSES[:un_acknowledged]
      t.boolean :recently_added, default: true

      t.timestamps
    end
  end
end
