class AddTitleToSignature < ActiveRecord::Migration[6.0]
  def up
    add_column :signatures, :title, :string
    Signature.first.update(title: 'Seeded Portal Signature')
    Signature.second.update(title: 'Seeded Curator Signature')
  end

  def down
    remove_column :signatures, :title, :string
  end
end
