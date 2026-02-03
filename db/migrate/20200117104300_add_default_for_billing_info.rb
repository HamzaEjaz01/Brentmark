class AddDefaultForBillingInfo < ActiveRecord::Migration[6.0]
  def change
    change_column :billing_infos, :address, :string, default: ''
    change_column :billing_infos, :city, :string, default: ''
    change_column :billing_infos, :state, :string, default: ''
    change_column :billing_infos, :zip_code, :string, default: ''
    change_column :billing_infos, :country, :string, default: User::DEFAULT_COUNTRY
  end
end
