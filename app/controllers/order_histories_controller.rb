# frozen_string_literal: true

class OrderHistoriesController < ApplicationController
  before_action :authenticate_user!, only: %i[show]
  before_action :set_order_history, only: %i[show edit update destroy soft_delete]

  rescue_from ExceptionHandler::ServiceError, with: :invoice_not_found

  def show
    raise ExceptionHandler::ServiceError.new('You are not Authorized to Access this Page') unless @order_history.user == current_user
    invoice = invoice_service.download_invoice_pdf(invoice_id: @order_history.external_invoice_id)

    send_data(
      invoice,
      type: 'application/pdf',
      filename: "Invoice-#{@order_history.external_invoice_id}.pdf",
      disposition: 'inline'
    )
  end

  def edit
    @order_history.qb_invoice_link = invoice_service.fetch_invoice_link(invoice_id: @order_history.external_invoice_id)

    respond_to do |format|
      format.html { redirect_to profile_path, alert: 'The requested action format is not supported.'}
      format.js
    end
  end

  def update
    @order_history.update(permitted_params)

    respond_to do |format|
      format.html { redirect_to profile_path, alert: 'The requested action format is not supported.'}
      format.js
    end
  end

  def soft_delete
    if @order_history.update(soft_delete: true)
      redirect_to bpanel_user_path(@order_history.user), alert: 'Order History has been deleted successfully.'
    end
  end

  private

  def set_order_history
    @order_history = Payment.find(params[:id])
  end

  def invoice_service
    @invoice_service ||= Quickbooks::Payments::Invoice.new
  end

  def invoice_not_found(exception)
    redirect_to profile_path, alert: exception.message
  end

  def permitted_params
    params.require(:payment).permit(:qb_invoice_link)
  end
end
