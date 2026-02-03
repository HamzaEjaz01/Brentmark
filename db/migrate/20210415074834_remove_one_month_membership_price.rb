class RemoveOneMonthMembershipPrice < ActiveRecord::Migration[6.0]
  def change
    remove_column :user_product_versions, :monthly_subs, :boolean, default: false
  end
end
