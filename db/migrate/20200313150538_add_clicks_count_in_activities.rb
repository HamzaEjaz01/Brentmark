class AddClicksCountInActivities < ActiveRecord::Migration[6.0]
  def change
    add_column :activities, :clicks_count, :integer, default: 0
  end
end
