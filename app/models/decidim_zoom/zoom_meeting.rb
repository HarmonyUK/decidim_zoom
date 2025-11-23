# app/models/decidim_zoom/zoom_meeting.rb
module DecidimZoom
  class ZoomMeeting < ApplicationRecord
    self.table_name = 'decidim_zoom_meetings'
    belongs_to :decidim_meeting, 
               class_name: 'Decidim::Meetings::Meeting',
               foreign_key: 'decidim_meeting_id'
    
    validates :zoom_meeting_id, presence: true, uniqueness: true
    
    # Check if the meeting is currently live
    def live?
      return false unless decidim_meeting.start_time
      
      now = Time.current
      start_time = decidim_meeting.start_time
      end_time = decidim_meeting.end_time || start_time + 2.hours
      
      now >= start_time - 15.minutes && now <= end_time
    end
    
    # Get meeting status with optional Zoom API verification
    # Returns: :live, :not_started, :ended, or :unknown
    # Also returns whether the status is from Zoom API or scheduled times
    def meeting_status
      # TEMPORARILY DISABLED: Zoom API status check to preserve API calls during testing
      # Uncomment the block below when ready to use API verification
      
      # # Try to get status from Zoom API first (cached for 5 minutes)
      # zoom_status = get_zoom_api_status
      # 
      # if zoom_status
      #   case zoom_status
      #   when 'started'
      #     return { status: :live, source: :zoom_api }
      #   when 'waiting'
      #     return { status: :not_started, source: :zoom_api }
      #   when 'finished'
      #     return { status: :ended, source: :zoom_api }
      #   end
      # end
      
      # Fallback to scheduled time-based status (currently always used)
      status = calculate_status_from_times
      { status: status, source: :scheduled }
    end
    
    # Generate SDK signature for joining
    def generate_sdk_signature(user_name:, role: 0)
      DecidimZoom::ZoomJwtService.generate_signature(
        meeting_number: zoom_meeting_id,
        role: role # 0 = participant, 1 = host
      )
    end
    
    private
    
    # TEMPORARILY DISABLED - Uncomment when ready to use
    # def get_zoom_api_status
    #   DecidimZoom::ZoomApiService.get_meeting_status(zoom_meeting_id)
    # rescue => e
    #   Rails.logger.warn "Failed to get Zoom API status for meeting #{zoom_meeting_id}: #{e.message}"
    #   nil
    # end
    
    def calculate_status_from_times
      return :unknown unless decidim_meeting.start_time
      
      now = Time.current
      start_time = decidim_meeting.start_time
      end_time = decidim_meeting.end_time
      
      if end_time.present? && end_time <= now
        :ended
      elsif start_time <= now
        :live
      else
        :not_started
      end
    end
  end
end
