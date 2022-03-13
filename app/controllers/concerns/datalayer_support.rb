# when using it, you should define a specific method `detect_locale`
module DatalayerSupport
  include Cart
  include GtmDatalayerHelper
  extend ActiveSupport::Concern
  DATALAYER_EVENTS_REF = {
    programs: {
      show: {
        event: 'view_item',
        payload: :item
      }
    },
    registrations: {
      create: {
        event: 'sign_up',
        payload: nil
      }
    },
    sessions: {
      create: {
        event: 'sign_in',
        payload: nil
      }
    },
    carts: {
      show: {
        event: 'view_cart',
        payload: :cart
      },
      add: {
        event: 'add_to_cart',
        payload: :item
      },
      remove: {
        event: 'remove_from_cart',
        payload: :item
      }
    },
    tickets: {
      create: {
        event: 'form_submitted',
        payload: nil
      }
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
      datalayer_payload
        .merge({ event: current_datalayer_event })
        .merge(datalayer_user_params)
    )
  end

  def datalayer_user_params
    return {} unless current_user

    { user_id: current_user.id }
  end

  def current_datalayer_event
    DATALAYER_EVENTS_REF[controller_name.to_sym][action_name.to_sym][:event]
  end

  def current_datalayer_payload
    DATALAYER_EVENTS_REF[controller_name.to_sym][action_name.to_sym][:payload]
  end

  # to implement in individual classes
  def datalayer_payload
    case current_datalayer_payload
    when nil
      {}
    when :item
      item_payload
    when :cart
      cart_payload
    end
  end

  def item_payload
    {
      item_id: @product.id,
      item_name: @product.item.yunoo_title,
      currency: @product.account.shop.currency,
      price: @product.price_cents,
      quantity: 1
    }
  end

  def cart_payload
    {
      currency: current_tenant.shop.currency,
      value: cart_total,
      items: cart_items_for_gtm
    }
  end
end
