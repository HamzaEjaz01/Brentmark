# frozen_string_literal: true

class RenameZipToZipCode < ActiveRecord::Migration[6.0]
  def change
    rename_column :users, :zip, :zip_code
    rename_column :billing_infos, :zip, :zip_code
  end
end
