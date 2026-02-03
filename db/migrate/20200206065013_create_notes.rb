class CreateNotes < ActiveRecord::Migration[6.0]
  def change
    create_table :notes do |t|
      t.string :subject
      t.text :content
      t.references :creator
      t.references :notable, polymorphic: true

      t.timestamps
    end
  end
end
