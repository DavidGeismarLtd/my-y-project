module RiseUp
  module Webhooks
    class GroupsController < BaseController

      def handle
        # log params for debugging
        Rails.logger.info("Processing RiseUp Group Webhook: #{params.inspect}")
        case params[:event_type]
        when 'group_created', 'group_updated'
          upsert
        when 'group_deleted', 'group_archived'
          archive
        else
          render json: { error: 'Unknown event type' }, status: :bad_request
        end
      end


      def upsert
        RiseUp::group.upsert_from_rise_up(lms_group_object, current_tenant)

        render json: { message: 'group upserted successfully' }, status: :ok
      end


      def archive
        group = RiseUp::group.find_by(lms_id: params[:content][:id])

        if group
          group.update(lifecycle: 'archived')
          render json: { message: 'group archived successfully' }, status: :ok
        else
          render json: { error: 'group not found' }, status: :not_found
        end
      end



      private

      def lms_group_object
        raw_params = group_params.to_h
        raw_params[:scopes] ||= []  # Set default only if not present
        Rails.logger.info("Incoming group_params: #{group_params.inspect}")
        @lms_group_object ||= RiseUp::ApiResource::Group.new(raw_params)
      end
      
      def group_params
      #  use the above example to define the expected parameters
        params.require(:content).permit(
          :id,
          :name,
          :reference,
          :created_date,
          :updated_date,
          :deleted_date,
          :name,
          :id_partner,
          :reference
        )
      end
    end
  end
end