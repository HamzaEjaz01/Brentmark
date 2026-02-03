# frozen_string_literal: true

class AddMonthlySubsInUserProductVersion < ActiveRecord::Migration[6.0]
  def change
    add_column :user_product_versions, :monthly_subs, :boolean, default: false
  end
end
