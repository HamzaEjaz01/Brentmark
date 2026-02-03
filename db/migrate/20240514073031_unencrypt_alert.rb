# frozen_string_literal: true

class UnencryptAlert < ActiveRecord::Migration[6.0]
  def change
    change_table :alerts, bulk: true do |t|
      t.string :unencrypt_title
      t.longtext :unencrypt_message
      t.boolean :unencrypt_general, default: true
    end
  end
end
