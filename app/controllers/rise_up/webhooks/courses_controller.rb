module RiseUp
  module Webhooks
    class CoursesController < ApplicationController
      skip_before_action :authenticate_user!
      skip_before_action :verify_authenticity_token

      def handle
        # log params for debugging
        Rails.logger.info("Processing RiseUp Course Webhook: #{params.inspect}")
        case params[:event_type]
        when 'course_created', 'course_updated'
          upsert
        when 'course_deleted', 'course_archived'
          archive
        else
          render json: { error: 'Unknown event type' }, status: :bad_request
        end
      end


      def upsert
        RiseUp::Training.upsert_from_rise_up(lms_course_object, current_tenant)

        render json: { message: 'Course upserted successfully' }, status: :ok
      end


      def archive
        course = RiseUp::Training.find_by(lms_id: params[:content][:id])

        if course
          course.update(lifecycle: 'archived')
          render json: { message: 'Course archived successfully' }, status: :ok
        else
          render json: { error: 'Course not found' }, status: :not_found
        end
      end



      private
      
      def lms_course_object
        raw_params = course_params.to_h
        raw_params[:scopes] ||= []  # Set default only if not present
        Rails.logger.info("Incoming course_params: #{course_params.inspect}")
        @lms_course_object ||= RiseUp::ApiResource::Training.new(raw_params)
      end

      def course_params
        params.require(:content).permit(:id, :title, :language, :reference, :edu_duration, :created_date, :updated_date, :deleted_date, skills: [], keywords: [], categories: [], scopes: [])
      end
    end
  end
end