# when using it, you should define a specific method `detect_locale`
module DatalayerSupport
  extend ActiveSupport::Concern
  included do
    after_action :set_datalayer, only: :create
  end

  protected

  def set_datalayer
    session[:datalayer_actions].push(
      datalayer_params.merge(datalayer_user_params)
    )
  end

  def datalayer_user_params
    return {} unless current_user

    { user_id: current_user.id }
  end

  # to implement in individual classes
  def datalayer_params
    {}
  end
end
