class CustomDirectUploadsController < ActiveStorage::DirectUploadsController
  # Should only allow null_session in API context, so request is JSON format
  protect_from_forgery with: :null_session, if: Proc.new { |c| c.request.format == 'application/json' }

  # Also, since authenticity verification by cookie is disabled, you should implement you own logic :
  # TODO
  # before_action :verify_user

  # private

  # def verify_user
  #   raise unless User.find(doorkeeper_token[:resource_owner_id])
  # end
end
