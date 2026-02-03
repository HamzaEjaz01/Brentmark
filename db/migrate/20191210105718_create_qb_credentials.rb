class CreateQbCredentials < ActiveRecord::Migration[6.0]
  def change
    create_table :qb_credentials do |t|
      t.text :access_token
      t.text :refresh_token

      t.timestamps
    end
  end
end
