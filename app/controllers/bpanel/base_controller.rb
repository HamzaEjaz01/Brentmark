# frozen_string_literal: true

module Bpanel
  class BaseController < ApplicationController
    include ApplicationHelper
    layout 'admin'

    before_action :authenticate_user!
    before_action :verify_administrator_role
    before_action :restrict_manager_role

    rescue_from ActiveRecord::RecordNotFound, with: :not_found
    private

    def verify_administrator_role
      redirect_to root_path, alert: 'You are not Authorized to Access this Page.' if true_user.client?
    end

    def not_found(error = nil)
      error = 'Not found' if error.blank?
      redirect_to(bpanel_root_path, alert: error)
    end

    def restrict_manager_role
      return if true_user.admin? || controller_name.in?(manager_accessible_controllers)

      redirect_to bpanel_root_path, alert: 'You are not Authorized to Access this Page.'
    end

    def manager_accessible_controllers
      %w[users user_product_versions notes]
    end
  end
end
