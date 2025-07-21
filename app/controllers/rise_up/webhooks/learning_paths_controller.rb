module RiseUp
  module Webhooks
    class LearningPathsController < ApplicationController
      skip_before_action :authenticate_user!
      skip_before_action :verify_authenticity_token

      def process
        case params[:event_type]
        when 'learning_path_created', 'learning_path_updated'
          upsert
        when 'learning_path_deleted', 'learning_path_archived'
          archive
        else
          render json: { error: 'Unknown event type' }, status: :bad_request
        end
      end


      def upsert
        RiseUp::TrainingPath.upsert_from_rise_up(lms_learning_path_object, current_tenant)

        render json: { message: 'learning_path upserted successfully' }, status: :ok
      end


      def archive
        learning_path = RiseUp::Training.find_by(lms_id: params[:content][:id])

        if learning_path
          learning_path.update(lifecycle: 'archived')
          render json: { message: 'learning_path archived successfully' }, status: :ok
        else
          render json: { error: 'learning_path not found' }, status: :not_found
        end
      end



      private
      
      def lms_learning_path_object
        @lms_learning_path_object ||= RiseUp::ApiResource::LearningPath.new(
          learning_path_params
        )
      end

      def learning_path_params
        params.require(:content).permit(:id, :title, :language, :reference, :edu_duration, :created_date, :updated_date, :deleted_date, skills: [], keywords: [], categories: [])
      end
    end
  end
end