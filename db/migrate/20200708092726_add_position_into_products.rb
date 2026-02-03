class AddPositionIntoProducts < ActiveRecord::Migration[6.0]
  def change
    add_column :products, :position, :integer
  end
end
