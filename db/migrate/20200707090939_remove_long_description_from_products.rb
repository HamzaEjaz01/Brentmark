class RemoveLongDescriptionFromProducts < ActiveRecord::Migration[6.0]
  def change
    Product.where.not(long_description: [nil, '']).find_each do |product|
      product.content_types.create(title: 'Description', content: product.long_description)
    end

    remove_column :products, :long_description, :longtext
  end
end
