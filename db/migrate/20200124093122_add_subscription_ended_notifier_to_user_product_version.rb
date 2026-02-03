class AddSubscriptionEndedNotifierToUserProductVersion < ActiveRecord::Migration[6.0]
  def change
    add_column :user_product_versions, :subscription_ended_notifier, :boolean, default: false
  end
end
