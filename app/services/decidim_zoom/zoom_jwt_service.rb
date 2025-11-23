# frozen_string_literal: true

require 'jwt'

module DecidimZoom
  class ZoomJwtService
    class << self
      def generate(meeting_id:, role:)
        payload = {
          sdkKey: Rails.application.secrets.zoom[:sdk_key],
          mn: meeting_id,
          role: role, # 0 for attendee, 1 for host
          iat: Time.now.to_i,
          exp: Time.now.to_i + 1.hour.to_i, # Token expires in 1 hour
          appKey: Rails.application.secrets.zoom[:api_key],
          user: {
            sdkKey: Rails.application.secrets.zoom[:sdk_key],
            sdkSecret: Rails.application.secrets.zoom[:sdk_secret]
          }
        }

        JWT.encode(payload, Rails.application.secrets.zoom[:sdk_secret], 'HS256')
      end

      def generate_sdk_signature(meeting_id:, user_name:, user_email:)
        timestamp = (Time.now.to_i * 1000) - 30000 # 30 seconds ago in milliseconds
        msg = Rails.application.secrets.zoom[:api_key] + meeting_id.to_s + user_name + user_email + timestamp.to_s
        hash = OpenSSL::HMAC.digest('SHA256', Rails.application.secrets.zoom[:api_secret], msg)
        signature = Base64.encode64(hash).strip()

        # Construct the final signature string expected by the Zoom SDK
        "#{Rails.application.secrets.zoom[:api_key]}.#{meeting_id}.#{timestamp}.#{signature}.1"
      end
    end
  end
end
