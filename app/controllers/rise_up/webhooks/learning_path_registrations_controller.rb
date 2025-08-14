  module RiseUp
    module Webhooks
      class LearningPathRegistrationsController < BaseController
        # cancel = unregister on riseup
        def handle
          case params[:event_type]
          when 'learning_path_registration_created', 
            create
          when 'learning_path_registration_updated'
            update
          when 'learning_path_registration_deleted', 'learning_path_registration_archived', 'learning_path_registration_cancelled'
            archive
          else
            render json: { error: 'Unknown event type' }, status: :bad_request
          end
        end

        def create
          # if the user associated with the registration does exist here,
          # we should create the registration
          
          Rails.logger.info "Processing learning_path registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"
          

          user = User.find_by(lms_id: params[:content][:user_id])
          learning_path = RiseUp::TrainingPath.find_by(lms_id: params[:content][:learning_path][:id])

          registration = fetch_corresponding_registration

          return render json: { error: 'Registration already exists' }, status: :conflict if registration

          if user && learning_path
            Registration.create(
              lms_id: params[:content][:id],
              user: user,
              learning_path: learning_path,
              lms_data: lms_learning_path_registration_object,
            )
            render json: { message: 'learning_path registration created successfully' }, status: :created
          else
            render json: { error: 'User or learning_path not found' }, status: :not_found
          end
        end

        def update
                    
          Rails.logger.info "Processing learning_path registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"

          registration = Registration.find_by(lms_id: params[:content][:id])

          if registration
            registration.update(
              lms_data: lms_learning_path_registration_object
            )
            render json: { message: 'learning_path registration updated successfully' }, status: :ok
          else
            render json: { error: 'learning_path registration not found' }, status: :not_found
          end
        end


        def archive

                    
          Rails.logger.info "Processing learning_path registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"


          registration = fetch_corresponding_registration

          if registration
            registration.archive!
            render json: { message: 'learning_path registration archived successfully' }, status: :ok
          else
            render json: { error: 'learning_path registration not found' }, status: :not_found
          end
        end


        def cancel

                    
          Rails.logger.info "Processing learning_path registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"

          registration = fetch_corresponding_registration

          if registration
            registration.cancel!
            render json: { message: 'learning_path registration canceled successfully' }, status: :ok
          else
            render json: { error: 'learning_path registration not found' }, status: :not_found
          end
        end
        

        def deleted
                    
          Rails.logger.info "Processing learning_path registration creation for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"
          
          registration = fetch_corresponding_registration

          if registration
            registration.delete!
            render json: { message: 'learning_path registration deleted successfully' }, status: :ok
          else
            render json: { error: 'learning_path registration not found' }, status: :not_found
          end
        end


        private

        def fetch_corresponding_registration
          @registration ||= Registration.find_by(lms_id: params[:content][:id])
          return @registration if @registration

          user = User.find_by(lms_id: params[:content][:user][:id])
          learning_path = RiseUp::TrainingPath.find_by(lms_id: params[:content][:learning_path][:id])

          @registration ||= Registration.find_by(user_id: user.id, learning_item_id: learning_path.id, learning_item_type: "RiseUp::TrainingPath") if user && learning_path
          @registration
        end
        
        def lms_learning_path_registration_object
          @lms_learning_path_registration_object ||= RiseUp::ApiResource::LearningPathRegistration.new(learning_path_registration_params)
        end

        def learning_path_registration_params
          # use the above example to define the expected parameters

          params.require(:content).permit(
            :created_date, 
            :updated_date, 
            :deleted_date, 
            :id, 
            :state, 
            :progress, 
            :score, 
            :total_time, 
            learning_path: [
              :created_date,
              :updated_date,
              :deleted_date,
              :id,
              :title,
              :id_partner
            ],
            user: [
              :created_date,
              :updated_date,
              :deleted_date,
              :id,
              :firstname,
              :lastname,
              :email,
              :username,
              :role,
              :id_partner,
              :language,
              :rhid
            ]
          )
        end
      end
    end
  end