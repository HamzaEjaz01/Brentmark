# frozen_string_literal: true

module BaseCategory
  extend ActiveSupport::Concern

  included do
    extend FriendlyId

    friendly_id :name, use: %i[sequentially_slugged finders]

    scope :active, -> { where(is_active: true) }

    validates :name, presence: true, uniqueness: { case_sensitive: false }

    def should_generate_new_friendly_id?
      slug.blank? || name_changed?
    end
  end
end
