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
          
          Rails.logger.info "Processing course registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"
          

          user = User.find_by(lms_id: params[:content][:user_id])
          course = RiseUp::Training.find_by(lms_id: params[:content][:course][:id])

          registration = fetch_corresponding_registration

          return render json: { error: 'Registration already exists' }, status: :conflict if registration

          if user && course
            Registration.create(
              lms_id: params[:content][:id],
              user: user,
              course: course,
              lms_data: lms_course_registration_object,
            )
            render json: { message: 'Course registration created successfully' }, status: :created
          else
            render json: { error: 'User or course not found' }, status: :not_found
          end
        end

        def update
                    
          Rails.logger.info "Processing course registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"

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


        def archive

                    
          Rails.logger.info "Processing course registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"


          registration = fetch_corresponding_registration

          if registration
            registration.archive!
            render json: { message: 'Course registration archived successfully' }, status: :ok
          else
            render json: { error: 'Course registration not found' }, status: :not_found
          end
        end


        def cancel

                    
          Rails.logger.info "Processing course registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"

          registration = fetch_corresponding_registration

          if registration
            registration.cancel!
            render json: { message: 'Course registration canceled successfully' }, status: :ok
          else
            render json: { error: 'Course registration not found' }, status: :not_found
          end
        end
        

        def deleted
                    
          Rails.logger.info "Processing course registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"
          
          registration = fetch_corresponding_registration

          if registration
            registration.delete!
            render json: { message: 'Course registration deleted successfully' }, status: :ok
          else
            render json: { error: 'Course registration not found' }, status: :not_found
          end
        end


        private

        def fetch_corresponding_registration
          @registration ||= Registration.find_by(lms_id: params[:content][:id])
          return @registration if @registration

          user = User.find_by(lms_id: params[:content][:user][:id])
          course = RiseUp::Training.find_by(lms_id: params[:content][:course][:id])

          @registration ||= Registration.find_by(user_id: user.id, learning_item_id: course.id, learning_item_type: "RiseUp::Training") if user && course
          @registration
        end
        
        def lms_course_registration_object
          @lms_course_registration_object ||= RiseUp::ApiResource::CourseRegistration.new(course_registration_params)
        end

        def course_registration_params
          params.require(:content).permit(
            :created_date, 
            :updated_date, 
            :deleted_date, 
            :id, 
            :state, 
            :progress, 
            :reference, 
            :score, 
            :total_time, 
            :first_connexion, 
            :last_connexion, 
            :user_validator,
            course: [:created_date, :updated_date, :deleted_date, :id, :title, :language, skills: [], reference: nil, categories: [], keywords: [], edu_duration: nil],
            user: [:created_date, :updated_date, :deleted_date, :id, :firstname, :lastname, :email, :username, :role, id_partner: nil, language: nil]
          )
        end
      end
    end
  end