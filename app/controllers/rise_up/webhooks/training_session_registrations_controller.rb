  module RiseUp
    module Webhooks
      class TrainingSessionRegistrationsController < BaseController
        # cancel = unregister on riseup
        def handle
          case params[:event_type]
          when 'training_session_registration_created', 
            create
          when 'training_session_registration_updated'
            update
          when 'training_session_registration_deleted', 'training_session_registration_archived', 'training_session_registration_cancelled'
            archive
          else
            render json: { error: 'Unknown event type' }, status: :bad_request
          end
        end

        def create
          # if the user associated with the registration does exist here,
          # we should create the registration
          
          Rails.logger.info "Processing training_session registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"
          

          user = User.find_by(lms_id: params[:content][:user_id])
          training_session = RiseUp::Session.find_by(lms_id: params[:content][:training_session][:id])

          registration = fetch_corresponding_registration

          return render json: { error: 'Registration already exists' }, status: :conflict if registration

          if user && training_session
            Registration.create(
              lms_id: params[:content][:id],
              user: user,
              training_session: training_session,
              lms_data: lms_training_session_registration_object,
            )
            render json: { message: 'training_session registration created successfully' }, status: :created
          else
            render json: { error: 'User or training_session not found' }, status: :not_found
          end
        end

        def update
                    
          Rails.logger.info "Processing training_session registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"

          registration = Registration.find_by(lms_id: params[:content][:id])

          if registration
            registration.update(
              lms_data: lms_training_session_registration_object
            )
            render json: { message: 'training_session registration updated successfully' }, status: :ok
          else
            render json: { error: 'training_session registration not found' }, status: :not_found
          end
        end


        def archive

                    
          Rails.logger.info "Processing training_session registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"


          registration = fetch_corresponding_registration

          if registration
            registration.archive!
            render json: { message: 'training_session registration archived successfully' }, status: :ok
          else
            render json: { error: 'training_session registration not found' }, status: :not_found
          end
        end


        def cancel

                    
          Rails.logger.info "Processing training_session registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"

          registration = fetch_corresponding_registration

          if registration
            registration.cancel!
            render json: { message: 'training_session registration canceled successfully' }, status: :ok
          else
            render json: { error: 'training_session registration not found' }, status: :not_found
          end
        end
        

        def deleted
                    
          Rails.logger.info "Processing training_session registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"
          
          registration = fetch_corresponding_registration

          if registration
            registration.delete!
            render json: { message: 'training_session registration deleted successfully' }, status: :ok
          else
            render json: { error: 'training_session registration not found' }, status: :not_found
          end
        end


        private

        def fetch_corresponding_registration
          @registration ||= Registration.find_by(lms_id: params[:content][:id])
          return @registration if @registration

          user = User.find_by(lms_id: params[:content][:user][:id])
          training_session = RiseUp::Session.find_by(lms_id: params[:content][:training_session][:id])

          @registration ||= Registration.find_by(user_id: user.id, learning_item_id: training_session.id, learning_item_type: "RiseUp::Session") if user && training_session
          @registration
        end
        
        def lms_training_session_registration_object
          @lms_training_session_registration_object ||= RiseUp::ApiResource::SessionSubscription.new(training_session_registration_params)
        end

        def training_session_registration_params
          params.require(:content).permit(
            :id,
            :created_date,
            :updated_date,
            :deleted_date,
            :state,
            :reference,
            :attended,
            user: [
              :id,
              :created_date,
              :updated_date,
              :deleted_date,
              :firstname,
              :lastname,
              :email,
              :username,
              :role,
              :id_partner,
              :language,
              :rhid
            ],
            training_session: [
              :id,
              :created_date,
              :updated_date,
              :deleted_date,
              :title,
              :reference,
              :seats,
              classroom_sessions: [
                :id,
                :created_date,
                :updated_date,
                :deleted_date,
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
                  :created_date,
                  :updated_date,
                  :deleted_date,
                  :reference,
                  course: [
                    :id,
                    :created_date,
                    :updated_date,
                    :deleted_date,
                    :title,
                    :language,
                    :edu_duration,
                    :reference,
                    skills: [],
                    categories: [],
                    keywords: [],
                    
                  ]
                ]
              ],
              course: [
                :id,
                :created_date,
                :updated_date,
                :deleted_date,
                :title,
                :language,
                :edu_duration,
                :reference,
                skills: [],
                categories: [],
                keywords: [],
              ]
            ]
          )
        end
      end
    end
  end