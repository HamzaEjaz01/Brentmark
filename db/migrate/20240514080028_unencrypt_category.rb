# frozen_string_literal: true

class UnencryptCategory < ActiveRecord::Migration[6.0]
  def change
    change_table :categories, bulk: true do |t|
      t.string :unencrypt_name
      t.boolean :unencrypt_is_active, default: true, null: false
    end
  end
end
