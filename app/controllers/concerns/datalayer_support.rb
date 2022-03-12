# when using it, you should define a specific method `detect_locale`
module DatalayerSupport
  extend ActiveSupport::Concern

  protected

  def set_datalayer
    session[:datalayer_actions].push(
      datalayer_params
        .merge({ event: datalayer_event })
        .merge(datalayer_user_params)
    )
  end

  def datalayer_user_params
    return {} unless current_user

    { user_id: current_user.id }
  end

  def datalayer_event
    ''
  end

  # to implement in individual classes
  def datalayer_params
    {}
  end
end
