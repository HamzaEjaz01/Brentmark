# frozen_string_literal: true

module SortConcern
  extend ActiveSupport::Concern

  included do
    helper_method :sort_column, :sort_direction
  end

  def sort_direction
    %w[asc desc].include?(params[:direction]) ? params[:direction] : default_direction
  end

  def sort_column
    controller_name.in?(positioned_controllers) ? :position : :created_at
  end

  private

  def default_direction
    controller_name.in?(positioned_controllers) ? :asc : DEFAULT_SORT_DIRECTION
  end

  def fetch_model_name
    fetch_controller_name.singularize.camelize.constantize
  end

  def fetch_controller_name
    {
      'profiles' => 'payments'
    }[controller_name] || controller_name
  end

  def positioned_controllers
    %w[products]
  end
end
