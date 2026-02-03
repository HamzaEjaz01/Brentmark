# frozen_string_literal: true

class UserCardService
  def initialize(user_card: nil)
    @user_card = user_card
  end

  def create(attrs:)
    user_card = UserCard.new(attrs)

    return user_card.errors unless user_card.save!

    user_card
  end

  def create_or_update_user_card(user:, attrs:)
    user_card = user.user_card || UserCard.new

    user_card = user_card.assign_attributes(attrs)

    return user_card.errors unless user_card.save!

    user_card
  end

  def update(attrs:)
    @user_card.assign_attributes(attrs)
    return @user_card.errors unless @user_card.save!

    @user_card
  end

  def validate_card_number(number:)
    detector = ::CreditCardValidations::Detector.new(number)
    detector.valid?
  end
end
