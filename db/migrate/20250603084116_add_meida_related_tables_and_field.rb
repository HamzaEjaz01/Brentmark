# frozen_string_literal: true

class AddMeidaRelatedTablesAndField < ActiveRecord::Migration[6.0]
  def change
    create_table :media_categories,
                 options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci" do |t|
      t.string :slug
      t.datetime :created_at, precision: 6, null: false
      t.datetime :updated_at, precision: 6, null: false
      t.string :name
      t.boolean :is_active, default: true, null: false

      t.index :name, unique: true
      t.index :slug, unique: true
    end

    # create default media categories
    [
      'Estate Planning',
      'Retirement Planning',
      'Financial Planning',
      'Instructional Training',
      'General Guidance'
    ].each do |category_name|
      MediaCategory.create(name: category_name)
    end

    create_table :media,
                 options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci" do |t|
      t.integer :media_type, null: false, default: 0
      t.integer :access_type, null: false, default: 0
      t.string :file
      t.string :file_2
      t.string :vimeo_file_id
      t.string :vimeo_file_2_id
      t.boolean :bundled, default: false
      t.references :product, null: false, foreign_key: true

      t.timestamps
    end

    create_table :media_media_categories, id: false,
                                          options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci" do |t|
      t.bigint :media_id, null: false
      t.bigint :media_category_id, null: false

      t.index %i[media_id media_category_id], unique: true
      t.index %i[media_category_id media_id], unique: true
    end

    create_table :media_products, id: false,
                                  options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci" do |t|
      t.bigint :media_id, null: false
      t.bigint :product_id, null: false

      t.index %i[media_id product_id], unique: true
      t.index %i[product_id media_id], unique: true
    end
  end
end
