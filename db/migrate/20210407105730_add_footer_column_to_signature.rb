class AddFooterColumnToSignature < ActiveRecord::Migration[6.0]
  def change
    add_column :signatures, :footer, :text
  end
end
