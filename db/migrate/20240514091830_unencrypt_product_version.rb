# frozen_string_literal: true

class UnencryptProductVersion < ActiveRecord::Migration[6.0]
  def change
    change_table :product_versions, bulk: true do |t|
      t.string :unencrypt_name
      t.string :unencrypt_version
    end
  end
end
