class AddCartIdToLineItems < ActiveRecord::Migration[6.0]
  def change
    add_reference :line_items, :cart, null: false, index: true
  end
end
