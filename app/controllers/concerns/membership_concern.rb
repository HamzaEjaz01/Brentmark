# frozen_string_literal: true

module MembershipConcern
  extend ActiveSupport::Concern

  def after_login_path_handler
    user_params = params.try(:[], 'user')
    curator_params = user_params.try(:[], 'from_curator')

    session[:from_curator] = true if curator_params
    redirect_path = stored_location_for(current_user)

    if user_params.try(:[], 'from_checkout')
      checkout_index_path
    elsif session[:from_curator]
      current_user.active_member? ? redirect_to_membership_content : products_path(category_id: Category.find_by(slug: "membership").id)
    elsif redirect_path&.include? "instructions"
      redirect_path
    else
      dashboard_path
    end
  end

  def redirect_to_membership_content
    response = membership_managment_service.find_or_create_member
    path = if response.success?
             membership_managment_service.private_section_url
           else
             flash[:alert] = response.parsed_response['message']
             dashboard_path
           end

    path
  end

  def membership_managment_service(user: nil)
    membership_managment_service ||= Membership::MembershipManagmentService.new(user: current_user || user)
  end
end
