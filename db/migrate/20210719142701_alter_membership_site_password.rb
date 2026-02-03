class AlterMembershipSitePassword < ActiveRecord::Migration[6.0]

  def up
  	change_column :users, :membership_site_password, :text
  end

  def down
  	change_column :users, :membership_site_password, :string
  end
end
