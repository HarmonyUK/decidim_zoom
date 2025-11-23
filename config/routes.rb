# frozen_string_literal: true
DecidimZoom::Engine.routes.draw do
  scope '/meetings' do
    get ':id/zoom', to: 'meetings#show', as: :zoom_meeting
    get ':id/signature', to: 'meetings#signature', as: :zoom_meeting_signature
  end
end
