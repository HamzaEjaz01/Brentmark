# frozen_string_literal: true

class MembershipsController < ApplicationController
  def index
    @memberships = Product.membership_products.page(params[:page]).per(Product::PER_PAGE_ON_SHOP)
  end

  private

  def set_membership
    @membership = Membership.find(params[:id])
  end
end
