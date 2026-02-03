# frozen_string_literal: true

class VimeoService
  def initialize(file_path = nil)
    @file_path = file_path
    @client = VimeoMe2::User.new(Rails.application.credentials.dig(Rails.env.to_sym, :vimeo, :access_token))
  end

  def upload(title:)
    File.open(@file_path, 'rb') do |file|
      video = @client.upload_video(file, name: title)
      video['uri'].split('/').last
    end
  rescue StandardError => e
    Rollbar.error(e, env: Rails.env)
    nil
  end

  def delete(video_id)
    @client.delete("https://api.vimeo.com/videos/#{video_id}")
  rescue StandardError => e
    Rollbar.error(e, video_id: video_id, env: Rails.env)
  end
end
