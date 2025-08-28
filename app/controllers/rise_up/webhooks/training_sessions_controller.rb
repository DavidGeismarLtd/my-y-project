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
        session_klass.upsert_from_rise_up(lms_session_object, current_tenant)

        render json: { message: 'Session upserted successfully' }, status: :ok
      end


      def archive
        session = session_klass.find_by(lms_id: params[:content][:id])

        if session
          session.update(lifecycle: 'archived')
          render json: { message: 'Session archived successfully' }, status: :ok
        else
          render json: { error: 'Session not found' }, status: :not_found
        end
      end



      private

      def session_klass
        if current_tenant.rise_up_session_mode_session_group?
          RiseUp::SessionGroup
        else
          RiseUp::Session
        end
      end

      def lms_session_object
        raw_params = session_params.to_h
        raw_params[:scopes] ||= []  # Set default only if not present
        Rails.logger.info("Incoming session_params: #{session_params.inspect}")
        @lms_session_object ||= current_tenant.lms_client.public_send(retrieve_session_method, raw_params[:id])
      end


      def retrieve_session_method
        if current_tenant.rise_up_session_mode_session_group?
          'retrieve_training_session_group'
        else
          'retrieve_training_session'
        end
      end

      def session_params
      #  use the above example to define the expected parameters
        params.require(:content).permit(
          :id
        )
      end
    end
  end
end