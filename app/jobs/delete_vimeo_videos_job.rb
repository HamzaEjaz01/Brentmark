# frozen_string_literal: true

class DeleteVimeoVideosJob < ApplicationJob
  def perform(vimeo_ids)
    vimeo_service = VimeoService.new

    vimeo_ids.each { |video_id| vimeo_service.delete(video_id) }
  end
end
