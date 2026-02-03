# frozen_string_literal: true

module Bpanel
  class MediaCategoriesController < BaseCategoriesController
    private

    def resource_name
      'Media category'
    end

    def category_class
      MediaCategory
    end
  end
end
