# frozen_string_literal: true

module DecidimZoom
  module MeetingDecorator
    extend ActiveSupport::Concern

    included do
      has_one :zoom_meeting,
              class_name: "DecidimZoom::ZoomMeeting",
              foreign_key: "decidim_meeting_id",
              dependent: :destroy

      after_create  :create_zoom_meeting_if_enabled
      after_update  :update_zoom_meeting_if_needed
      after_destroy :delete_zoom_meeting_if_present
    end

    def zoom_enabled?
      component&.settings&.enable_zoom_integration
    end

    private

def create_zoom_meeting_if_enabled
  return unless type_of_meeting == "online" && zoom_enabled?

  DecidimZoom::CreateZoomMeeting.call(self) do
    on :ok do |zoom|
      Rails.logger.info "Zoom meeting created: #{zoom.id}"
    end
    on :error do |error|
      Rails.logger.warn "Zoom creation failed: #{error}"
    end
    on :invalid do
      Rails.logger.warn "Invalid meeting for Zoom integration"
    end
  end
end

def update_zoom_meeting_if_needed
  return unless zoom_meeting && (saved_change_to_start_time? || saved_change_to_end_time?)

  DecidimZoom::UpdateZoomMeeting.call(self) do
    on :ok do |zoom|
      Rails.logger.info "Zoom meeting updated: #{zoom.id}"
    end
    on :error do |error|
      Rails.logger.warn "Zoom update failed: #{error}"
    end
    on :invalid do
      Rails.logger.warn "Cannot update: Zoom meeting not found"
    end
  end
end
  end
end

