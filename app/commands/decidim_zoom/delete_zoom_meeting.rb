# frozen_string_literal: true

module DecidimZoom
  class DeleteZoomMeeting < Rectify::Command
    def initialize(meeting)
      @zoom = meeting.zoom_meeting
    end

    def call
      return broadcast(:ok) unless @zoom

      DecidimZoom::ZoomApiService.delete_meeting(@zoom.zoom_meeting_id)
      @zoom.destroy!
      broadcast(:ok)
    end
  end
end
