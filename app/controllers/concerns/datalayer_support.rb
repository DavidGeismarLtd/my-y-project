# when using it, you should define a specific method `detect_locale`
module DatalayerSupport
  include GtmDatalayerHelper
  extend ActiveSupport::Concern
  DATALAYER_EVENTS_REF = {
    programs: {
      show: 'view_item'
    },
    registrations: {
      create: 'sign_up'
    },
    sessions: {
      create: 'sign_in'
    },
    carts: {
      show: 'view_cart',
      add: 'add_to_cart',
      remove: 'remove_from_cart'
    },
    tickets: {
      create: 'form_submitted'
    }
  }

  included do
    after_action :set_datalayer, only: hooks_for_controller, if: :should_render_datalayer_js
  end

  class_methods do
    def hooks_for_controller
      DATALAYER_EVENTS_REF[controller_name.to_sym].keys
    end
  end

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
    DATALAYER_EVENTS_REF[controller_name.to_sym][action_name]
  end

  # to implement in individual classes
  def datalayer_params
    {}
  end
end
