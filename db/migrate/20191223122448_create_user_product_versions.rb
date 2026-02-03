class CreateUserProductVersions < ActiveRecord::Migration[6.0]
  def change
    create_table :user_product_versions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.references :product_version, foreign_key: true
      t.references :line_item, null: false, foreign_key: true
      t.references :payment, null: false, foreign_key: true
      t.string :license, null: false, index: true
      t.boolean :autorenew, default: false, null: false

      t.timestamps
    end
  end
end
