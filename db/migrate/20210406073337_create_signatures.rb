class CreateSignatures < ActiveRecord::Migration[6.0]
  def up
    create_table :signatures do |t|
      t.text :body, null: false
      t.integer :signature_type, null: false, default: 0

      t.timestamps
    end
    Signature.create!(
      [
        { body: '<p>Portal Signature</p>', signature_type: 0 },
        { body: '<p>Curator Signature</p>', signature_type: 1 }
      ]
    )
  end

  def down
    drop_table :signatures
  end
end
