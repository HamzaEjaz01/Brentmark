class AddSignatureToNotifications < ActiveRecord::Migration[6.0]
  def change
    add_reference :notifications, :signature, index: true
  end
end
