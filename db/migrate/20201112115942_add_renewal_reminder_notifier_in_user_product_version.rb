# frozen_string_literal: true

class AddRenewalReminderNotifierInUserProductVersion < ActiveRecord::Migration[6.0]
  def change
    add_column :user_product_versions, :renewal_reminder_notifier, :boolean, default: false
  end
end
