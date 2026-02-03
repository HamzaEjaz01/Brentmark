class AddPaymentIdToLineItems < ActiveRecord::Migration[6.0]
  def change
    add_reference :line_items, :payment, foreign_key: true
  end
end
