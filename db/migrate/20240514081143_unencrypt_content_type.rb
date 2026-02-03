# frozen_string_literal: true

class UnencryptContentType < ActiveRecord::Migration[6.0]
  def change
    change_table :content_types, bulk: true do |t|
      t.string :unencrypt_title
      t.longtext :unencrypt_content
      t.integer :unencrypt_position
    end
  end
end
