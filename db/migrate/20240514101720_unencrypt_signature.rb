# frozen_string_literal: true

class UnencryptSignature < ActiveRecord::Migration[6.0]
  def change
    change_table :signatures, bulk: true do |t|
      t.text :unencrypt_body
      t.text :unencrypt_footer
      t.string :unencrypt_title
    end
  end
end
