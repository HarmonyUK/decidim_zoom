# frozen_string_literal: true

module DecidimZoom
  class MeetingsController < DecidimZoom::ApplicationController
    layout "decidim_zoom/application"

    def show
      @meeting      = Decidim::Meetings::Meeting.find(params[:id])
      @zoom_meeting = @meeting.zoom_meeting

      return redirect_to decidim.root_path, alert: "No Zoom meeting associated" unless @zoom_meeting

      # Generate fresh signature for this request
      @signature = DecidimZoom::ZoomJwtService.generate(
        topic: @zoom_meeting.zoom_meeting_id.to_s,
        role: 0  # 0 = attendee
      )
    end
  end
end
