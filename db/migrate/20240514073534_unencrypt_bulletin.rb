# frozen_string_literal: true

class UnencryptBulletin < ActiveRecord::Migration[6.0]
  def change
    add_column :bulletins, :unencrypt_recently_added, :boolean, default: true
  end
end
