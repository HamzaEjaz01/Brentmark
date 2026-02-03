# frozen_string_literal: true

module Bpanel
  class SignaturesController < BaseController
    before_action :set_signature, only: %i[show edit update destroy]

    def index
      @signatures = Signature.page(params[:page]).per(Signature::PER_PAGE)
    end

    def new
      @signature = Signature.new
    end

    def create
      @signature = Signature.new(signature_params)

      if @signature.save
        redirect_to bpanel_signatures_path(), notice: 'Signature successfully created.'
      else
        render :new
      end
    end

    def show; end

    def edit; end

    def update
      return render :edit unless @signature.update(signature_params)

      redirect_to bpanel_signatures_path, notice: 'Signature is successfully updated.'
    end

    def destroy
      @signature.destroy
      redirect_to bpanel_signatures_url, notice: 'Signature successfully destroyed.'
    end

    private

    def set_signature
      @signature = Signature.find_by(id: params[:id])
    end

    def signature_params
      params.require(:signature).permit(:body, :footer, :title, :signature_type)
    end
  end
end
