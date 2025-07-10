module Api
  module V1
    class BaseController < ActionController::API
      before_action :authenticate_request

      rescue_from ActiveRecord::RecordNotFound do |_exception|
        render json: { error: 'Record not found' }, status: :not_found
      end

      rescue_from StandardError do |exception|
        render json: { error: exception.message }, status: :internal_server_error
      end

      private

      def authenticate_request
        api_key = request.headers['Authorization']
        render json: { error: 'Unauthorized' }, status: :unauthorized unless api_key == ENV.fetch('YUNOO_API_KEY')
      end
    end
  end
end
