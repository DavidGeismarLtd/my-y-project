  module RiseUp
    module Webhooks
      class CourseRegistrationsController < ApplicationController
        skip_before_action :authenticate_user!
        skip_before_action :verify_authenticity_token

        def process
          case params[:event_type]
          when 'course_registration_created', 
            create
          when 'course_registration_updated'
            update
          when 'course_registration_deleted', 'course_registration_archived'
            archive
          else
            render json: { error: 'Unknown event type' }, status: :bad_request
          end
        end

        def create
          # if the user associated with the registration does exist here,
          # we should create the registration

          user = User.find_by(lms_id: params[:content][:user_id])
          course = RiseUp::Training.find_by(lms_id: params[:content][:course][:id])

          if user && course
            Registration.create(
              lms_id: params[:content][:id],
              user: user,
              course: course,
              lms_data: lms_course_registration_object,
            )
          end
        end

        def update
          registration = Registration.find_by(lms_id: params[:content][:id])

          if registration
            registration.update(
              lms_data: lms_course_registration_object
            )
            render json: { message: 'Course registration updated successfully' }, status: :ok
          else
            render json: { error: 'Course registration not found' }, status: :not_found
          end
        end


        # def archive
        #   course = RiseUp::Training.find_by(lms_id: params[:content][:id])

        #   if course
        #     course.update(lifecycle: 'archived')
        #     render json: { message: 'Course archived successfully' }, status: :ok
        #   else
        #     render json: { error: 'Course not found' }, status: :not_found
        #   end
        # end



        private
        
        def lms_course_registration_object
          @lms_course_registration_object ||= RiseUp::CourseRegistration.new(course_registration_params)
        end

        def course_registraticourse_registration_paramson_params
          {}
        end
      end
    end
  end