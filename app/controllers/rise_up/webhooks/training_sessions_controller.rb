module RiseUp
  module Webhooks
    class TrainingSessionsController < BaseController

      def handle
        # log params for debugging
        Rails.logger.info("Processing RiseUp Training Session Webhook: #{params.inspect}")
        case params[:event_type]
        when 'training_session_created', 'training_session_updated'
          upsert
        when 'training_session_deleted', 'training_session_archived'
          archive
        else
          render json: { error: 'Unknown event type' }, status: :bad_request
        end
      end


      def upsert
        RiseUp::Session.upsert_from_rise_up(lms_session_object, current_tenant)

        render json: { message: 'Session upserted successfully' }, status: :ok
      end


      def archive
        session = RiseUp::Session.find_by(lms_id: params[:content][:id])

        if session
          session.update(lifecycle: 'archived')
          render json: { message: 'Session archived successfully' }, status: :ok
        else
          render json: { error: 'Session not found' }, status: :not_found
        end
      end



      private

      def lms_session_object
        raw_params = session_params.to_h
        raw_params[:scopes] ||= []  # Set default only if not present
        Rails.logger.info("Incoming session_params: #{session_params.inspect}")
        @lms_session_object ||= RiseUp::ApiResource::Session.new(raw_params)
      end
      def session_params
      #  use the above example to define the expected parameters
        params.require(:content).permit(
          :id,
          :title,
          :reference,
          :seats,
          classroom_sessions: [
            :id,
            :title,
            :start_date,
            :end_date,
            :timezone,
            :state,
            :meeting_url,
            :location,
            :language,
            :room,
            :edu_duration,
            :seats,
            :reference,
            module: [ 
              :id,
              :reference,
              course: [
                :id,
                :title,
                :language,
                skills: [],
                reference: nil,
                categories: [],
                keywords: [],
                edu_duration: nil
              ]
            ]
          ],
          course: [
            :id,
            :title,
            :language,
            skills: [],
            reference: nil,
            categories: [],
            keywords: [],
            edu_duration: nil
          ]
        )
      end
    end
  end
end