class CreateContentTypes < ActiveRecord::Migration[6.0]
  def change
    create_table :content_types do |t|
      t.string :title
      t.longtext :content
      t.references :product

      t.timestamps
    end
  end
end
