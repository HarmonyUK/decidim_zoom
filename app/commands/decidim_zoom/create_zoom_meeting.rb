# frozen_string_literal: true

module DecidimZoom
  class CreateZoomMeeting < Rectify::Command
    def initialize(meeting)
      @meeting = meeting
    end

    def call
      return broadcast(:invalid) unless meeting.online?

      api_response = DecidimZoom::ZoomApiService.create_meeting(meeting_payload)

      unless api_response
  return broadcast(:error, "Failed to create Zoom meeting")
end

      zoom = DecidimZoom::ZoomMeeting.create!(
        decidim_meeting: @meeting,
        zoom_meeting_id: api_response["id"],
        zoom_meeting_password: api_response["password"],
        join_url: api_response["join_url"],
        start_url: api_response["start_url"],
        metadata: api_response.except("id", "password", "join_url", "start_url")
      )

      broadcast(:ok, zoom)
    end

    private

    attr_reader :meeting

    def meeting_payload
      {
        topic: extract_title,
        type: 2, # scheduled meeting
        start_time: meeting.start_time.utc.iso8601,
        duration: ((meeting.end_time - meeting.start_time) / 60).to_i,
        timezone: "UTC",
        password: SecureRandom.alphanumeric(10),
        settings: {
          host_video: true,
          participant_video: true,
          join_before_host: false,
          mute_upon_entry: true,
          waiting_room: false
        }
      }
    end

    def extract_title
      # meeting.title is a translatable field (hash), so we need to extract the string value
      case meeting.title
      when Hash
        # Try current locale first, then English, then first non-empty value
        meeting.title[I18n.locale.to_s] ||
          meeting.title["en"] ||
          meeting.title.values.find { |v| v.present? } ||
          "Untitled Meeting"
      else
        # Fallback if it's already a string (shouldn't happen, but be defensive)
        meeting.title.to_s
      end
    end
  end
end
