class ChangeColumnTypeOfDescriptionsInProducts < ActiveRecord::Migration[6.0]
  def up
    change_column :products, :long_description, :longtext
    change_column :products, :short_description, :longtext
  end

  def down
    change_column :products, :short_description, :text
    change_column :products, :long_description, :text
  end
end
