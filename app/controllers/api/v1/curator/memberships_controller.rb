# frozen_string_literal: true

class Api::V1::Curator::MembershipsController < Api::V1::ApplicationController
  def verify_user
    user = User.find_by(email: params[:email])

    if user&.active_memberships&.present?
      render json: { message: 'valid user' }, status: :ok
    else
      render json: { message: 'invalid user' }, status: :bad_request
    end
  end

  def verify_user_curator
	user = User.find_by(email: params[:email])

    if user&.active_memberships&.present?
      render json: { message: 'valid user' }, status: :ok
    else
      render json: { message: 'invalid user' }, status: :bad_request
    end
  end
end
