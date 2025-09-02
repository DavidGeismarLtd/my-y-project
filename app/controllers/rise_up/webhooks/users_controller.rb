  module RiseUp
    module Webhooks
      class UsersController < BaseController
        ACCOUNTS_WITH_CUSTOM_ACTIONS = %w[fffa].freeze
        def handle
          case params[:event_type]
          when 'user_created'
            create
          when 'user_updated'
            update
          when 'user_deleted', 'user_archived'
            archive
          else
            render json: { error: 'Unknown event type' }, status: :bad_request
          end
        end

        def create
          Rails.logger.info "Processing user creation for LMS ID: #{params[:content][:id]}"
          if ACCOUNTS_WITH_CUSTOM_ACTIONS.include?(current_tenant.name.parameterize.underscore)
            ::Users::Webhooks::OnRiseUpCreate::CustomActionJob.perform_later(lms_user, current_tenant.id)
          end
          # just render 200 # no message
          render json: {}, status: :ok
        end

        def update

          Rails.logger.info "Processing user update for LMS ID: #{params[:content][:id]}"
          Rails.logger.info "current tenant: #{current_tenant.name}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"

          Rails.logger.info "Processing user update for LMS ID: #{params[:content][:id]}"
          if ACCOUNTS_WITH_CUSTOM_ACTIONS.include?(current_tenant.name.parameterize.underscore)
            ::Users::Webhooks::OnRiseUpUpdate::CustomActionJob.perform_later(lms_user, current_tenant.id)
          end

          user = User.find_by(lms_id: params[:content][:id]) || User.find_by(email: params[:content][:email])
          if user
            user.update(
              first_name: lms_user["firstname"],
              last_name: lms_user["lastname"],
              lms_email: lms_user["email"],
              username: lms_user["username"],
              lms_data: lms_user,
              lms_id: lms_user["id"]
            )
            render json: { message: 'User updated successfully' }, status: :ok
          else
            render json: { error: 'User not found' }, status: :ok
          end
        end


        def archive
          Rails.logger.info "Processing user archive for LMS ID: #{params[:content][:id]}"

          # log the all payload for debugging
          Rails.logger.info "Payload: #{params[:content].inspect}"

          Rails.logger.info "Processing user archive for LMS ID: #{params[:content][:id]}"
          if ACCOUNTS_WITH_CUSTOM_ACTIONS.include?(current_tenant.name.parameterize.underscore)
            ::Users::Webhooks::OnRiseUpArchive::CustomActionJob.perform_later(lms_user, current_tenant.id)
          end

          render json: {}, status: :ok
        end


        private

        def lms_user
          @lms_user ||= params
            .require(:content)
            .permit(
              :created_date, :updated_date, :deleted_date, :id,
              :firstname, :lastname, :email, :username, :role,
              :id_partner, :language, :rhid, :customfields
            )
            .to_h
            .with_indifferent_access
        end
      end
    end
  end