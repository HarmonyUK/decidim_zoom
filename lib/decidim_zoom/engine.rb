# decidim_zoom/lib/decidim_zoom/engine.rb
# frozen_string_literal: true

module DecidimZoom
  class Engine < ::Rails::Engine
    isolate_namespace DecidimZoom

    # Register our packs
    initializer "decidim_zoom.webpacker.assets_path" do
      Decidim.register_assets_path File.expand_path("app/packs", root)
    end

    # Inject Zoom SDK safely
    initializer "decidim_zoom.inject_sdk" do
      Rails.application.config.to_prepare do
        Decidim::Meetings::MeetingsController.class_eval do
          before_action :set_zoom_pack_flag, only: :show

          private

          def set_zoom_pack_flag
            @load_zoom_pack = @meeting&.respond_to?(:zoom_meeting) && @meeting.zoom_meeting&.present?
          end
        end
      end
    end

    # Component setting
    initializer "decidim_zoom.component_settings" do
      Decidim.find_component_manifest(:meetings)&.settings(:global) do |settings|
        settings.attribute :enable_zoom_integration, type: :boolean, default: false
      end
    end

    # Decorate Meeting model
    config.to_prepare do
      require_dependency "decidim_zoom/meeting_decorator"
      Decidim::Meetings::Meeting.include DecidimZoom::MeetingDecorator
    end
  end
end
