# frozen_string_literal: true

class CouponService
  def initialize(user: nil, code: nil, coupon_code: nil, cart: nil)
    @user = user
    @coupon_code = coupon_code
    @coupon_code ||= CouponCode.find_by(code: code) if code
    @cart = cart
  end

  def valid_code?
    raise ExceptionHandler::ServiceError, 'Invalid Coupon Code.' unless @coupon_code

    verify_existing_line_items

    if @coupon_code.expiry && @coupon_code.expiry < Time.current
      raise ExceptionHandler::ServiceError, 'Expired Coupon Code.'
    end

    return if @coupon_code.active_from.blank? || @coupon_code.active_from <= Time.current

    raise ExceptionHandler::ServiceError, 'Invalid Coupon Code.'
  end

  def associate_coupon_to_user
    valid_code?

    user_coupon_code = UserCouponCode.find_or_create_by(coupon_code: @coupon_code, user: @user)
    raise ExceptionHandler::ServiceError, 'Coupon Code Already Redeemed.' unless user_coupon_code.can_redeem?

    @coupon_code
  end

  private

  def verify_existing_line_items
    invalid_coupon = (@coupon_code.products & @cart.pending_line_items.map(&:product)).blank?

    raise ExceptionHandler::ServiceError, 'No LineItem found in cart for this coupon code' if invalid_coupon
  end
end
