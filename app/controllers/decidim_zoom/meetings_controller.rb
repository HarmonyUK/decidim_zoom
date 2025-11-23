# frozen_string_literal: true
module DecidimZoom
  class MeetingsController < DecidimZoom::ApplicationController
    include Decidim::Meetings::MeetingsHelper

    before_action :set_meeting
    before_action :authenticate_user!
    before_action :ensure_meeting_published
    layout "decidim_zoom/application"

    def show
      @jwt = DecidimZoom::ZoomJwtService.generate(
        meeting_id: @zoom_meeting.zoom_meeting_id,
        role: 0
      )
    end

    def signature
      render json: {
        signature: DecidimZoom::ZoomJwtService.generate(
          meeting_id: @zoom_meeting.zoom_meeting_id,
          role: 0
        )
      }
    end

    private

    def set_meeting
      @meeting = Decidim::Meetings::Meeting.find(params[:id])
      @zoom_meeting = @meeting.zoom_meeting
      render plain: "Zoom meeting not configured", status: :not_found unless @zoom_meeting
    end

    def ensure_meeting_published
      render plain: "Meeting not published", status: :forbidden unless @meeting.published?
    end
  end
end
