# frozen_string_literal: true

class UserFilterService < ApplicationService
  attr_reader :params, :user_role, :sort_direction, :sort_column

  def initialize(params, user_role, sort_column, sort_direction)
    @params = params
    @user_role = user_role
    @sort_column = sort_column
    @sort_direction = sort_direction
  end

  def call
    filter_params = params.fetch(:filter, {}).permit(User.filter_fields).to_h.delete_if { |_, value| value.blank? }

    filter_not_confirmed = filter_params[:email_sent]&.to_sym == User::INVITATION_TYPES[:confirm_invitation]
    filter_params.delete(:email_sent) if filter_not_confirmed

    users = search_users(filter_params, filter_not_confirmed)
  end

  private

  def search_users(filter_params, filter_not_confirmed)
    users = Searchable.call(
      klass_relation: user_role,
      search_term: params[:term],
      filter: filter_params,
      sort: { column: sort_column, sort: sort_direction }
    )
    users = users.where(imported: true, sign_in: false) if filter_params[:email_sent].present?
    users = users.not_confirmed if filter_not_confirmed

    users
  end
end
