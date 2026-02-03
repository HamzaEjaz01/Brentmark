class AddPositionIntoContentType < ActiveRecord::Migration[6.0]
  def change
    add_column :content_types, :position, :integer
  end
end
