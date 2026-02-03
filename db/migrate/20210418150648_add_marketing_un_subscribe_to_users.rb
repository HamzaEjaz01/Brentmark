class AddMarketingUnSubscribeToUsers < ActiveRecord::Migration[6.0]
  def change
    add_column :users, :curator_marketing_email, :boolean, default: true
    add_column :users, :portal_marketing_email, :boolean, default: true
    rename_column :users, :curator_email, :curator_product_email
    rename_column :users, :portal_email, :portal_product_email
  end
end
