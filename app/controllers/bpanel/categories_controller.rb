# frozen_string_literal: true

module Bpanel
  class CategoriesController < BaseCategoriesController
    private

    def resource_name
      'Category'
    end

    def category_class
      Category
    end
  end
end
