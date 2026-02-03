class AddActiveFlagToCategories < ActiveRecord::Migration[6.0]
  def change
    add_column :categories, :is_active, :boolean, null: false, default: true
  end
end
