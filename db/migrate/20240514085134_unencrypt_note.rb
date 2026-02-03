# frozen_string_literal: true

class UnencryptNote < ActiveRecord::Migration[6.0]
  def change
    change_table :notes, bulk: true do |t|
      t.string :unencrypt_subject
      t.text :unencrypt_content
    end
  end
end
