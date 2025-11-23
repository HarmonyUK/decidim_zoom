# frozen_string_literal: true

module DecidimZoom
  class ZoomApiService
    BASE_URL = "https://api.zoom.us/v2".freeze

    class << self
      def create_meeting(payload)
        post("/users/#{user_id}/meetings", payload)
      end

      def update_meeting(meeting_id, payload)
        patch("/meetings/#{meeting_id}", payload)
      end

      def delete_meeting(meeting_id)
        delete("/meetings/#{meeting_id}")
      end

      # Get meeting details and status from Zoom API
      # Cached for 5 minutes to avoid hitting rate limits
      def get_meeting(meeting_id)
        Rails.cache.fetch("zoom_meeting_status_#{meeting_id}", expires_in: 5.minutes) do
          get("/meetings/#{meeting_id}")
        end
      end

      # Get real-time meeting status: 'waiting', 'started', or 'finished'
      # Returns nil if API call fails (graceful degradation)
      def get_meeting_status(meeting_id)
        meeting_data = get_meeting(meeting_id)
        return nil unless meeting_data

        # Zoom API returns status field for live meetings
        meeting_data["status"]
      rescue => e
        Rails.logger.warn "Failed to get Zoom meeting status: #{e.message}"
        nil
      end

      private

      def user_id
        Rails.application.secrets.zoom[:user_id] || raise("No Zoom user ID configured - set ZOOM_USER_ID env var")
      end

      def get(path)
        request(:get, path, {})
      end

      def post(path, payload)
        request(:post, path, payload)
      end

      def patch(path, payload)
        request(:patch, path, payload)
      end

      def delete(path)
        request(:delete, path, {})
      end

      def request(method, path, payload)
        response = HTTParty.send(
          method,
          "#{BASE_URL}#{path}",
          headers: headers,
          body: payload.to_json,
          timeout: 15
        )

        return parsed_body(response) if response.success?

        log_error(response)
        nil
      rescue => e
        Rails.logger.error "Zoom API exception: #{e.class} – #{e.message}"
        nil
      end

      def headers
        {
          "Authorization" => "Bearer #{access_token}",
          "Content-Type" => "application/json"
        }
      end

      def access_token
        Rails.cache.fetch("zoom_access_token", expires_in: 50.minutes) do
          response = HTTParty.post(
            "https://api.zoom.us/oauth/token",
            body: {
                   grant_type: "account_credentials",
                   account_id: Rails.application.secrets.zoom[:account_id]
                  },
            headers: {
                      "Authorization" => "Basic " + Base64.strict_encode64("#{Rails.application.secrets.zoom[:client_id]}:#{Rails.application.secrets.zoom[:client_secret]}")
                     },
            timeout: 10
          )

          if response.success?
            parsed_response = JSON.parse(response.body)
            parsed_response["access_token"]
          else
            Rails.logger.error "Zoom OAuth error #{response.code}: #{response.body}"
            nil
          end
        end || raise("Failed to get Zoom access token - check credentials/scopes")
      end

      def parsed_body(response)
        JSON.parse(response.body)
      rescue JSON::ParserError
        response.body
      end

      def log_error(response)
        error = begin
          JSON.parse(response.body)["message"]
        rescue
          response.body
        end
        Rails.logger.error "Zoom API error #{response.code}: #{error}"
      end
    end
  end
end
