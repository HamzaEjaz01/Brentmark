# frozen_string_literal: true

class CardManagementService
  attr_reader :user

  def initialize(user:)
    @user = user
  end

  def create_card(body:)
    @user = manage_customer_service.create(user: user) unless user.qb_id
    return raise ExceptionHandler::ServiceError, @user if @user.is_a? String

    card_response = quickbooks_create_card(body)
    create_user_card(response: card_response)

    yield(Trigger, NoTrigger)
  end

  def update_card(external_card_id:, body:)
    UserCard.transaction do
      card_response = quickbooks_create_card(body)
      quickbooks_delete_card(external_card_id)

      create_user_card(response: card_response)
      yield(Trigger, NoTrigger)
    end
  end

  def delete_card(external_card_id:)
    quickbooks_delete_card(external_card_id)
    user.user_card.destroy

    yield(Trigger, NoTrigger)
  end

  private

  def create_user_card(response:)
    attrs = {
      external_card_id: response['id'],
      card_last4: response['number'].last(4),
      card_exp_month: response['expMonth'],
      card_exp_year: response['expYear'],
      card_type: response['cardType']
    }

    user.create_user_card(attrs)
  end

  def quickbooks_delete_card(external_card_id)
    @quickbooks_delete_card ||= Quickbooks::Payments::Card.new(user: user).delete_card(external_card_id)
  end

  def quickbooks_create_card(body)
    @quickbooks_create_card ||= Quickbooks::Payments::Card.new(user: user, body: body).create
  end

  def manage_customer_service
    @manage_customer_service ||= Quickbooks::CustomerService.new
  end
end
