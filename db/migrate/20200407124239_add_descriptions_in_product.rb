class AddDescriptionsInProduct < ActiveRecord::Migration[6.0]
  def change
    add_column :products, :long_description, :text
    add_column :products, :short_description, :text
  end
end
