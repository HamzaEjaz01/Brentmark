# frozen_string_literal: true

class ConfirmationsController < Devise::ConfirmationsController
  layout 'my_account'

  def show
    super
  end

  def after_confirmation_path_for(_, _)
    return my_account_path(checkout: true, from_curator: params[:from_curator]) if ActiveModel::Type::Boolean.new.cast(params[:from_checkout]).present?

    new_user_session_path(from_curator: params[:from_curator])
  end
end
