# frozen_string_literal: true

module Bpanel
  class TinyMcesController < BaseController
    include ImageUploadConcern

    skip_before_action :verify_authenticity_token, only: [:upload]

    def upload
      file_url = upload_to_s3(params[:file], params[:type])
      render json: { 'location': file_url }

    rescue StandardError => e
      render json: { 'error': e.message }
    end
  end
end
