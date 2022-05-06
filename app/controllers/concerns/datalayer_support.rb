# when using it, you should define a specific method `detect_locale`
module DatalayerSupport
  include Cart
  include GtmDatalayerHelper

  extend ActiveSupport::Concern

  DATALAYER_EVENTS_REF = Rails.application.config.datalayer_config

  included do
    before_action :set_datalayer, only: hooks_for_controller, if: :should_render_datalayer_js
  end

  class_methods do
    def hooks_for_controller
      DATALAYER_EVENTS_REF[controller_name.to_sym].keys
    end
  end

  protected

  def set_datalayer
    # check how/should handle xhr ?
    return if request.xhr?

    session[:datalayer_actions].push(datalayer_actions_payload)
  end

  def datalayer_actions_payload
    datalayer_payload
      .merge({ event: current_datalayer_event })
      .merge(datalayer_user_params)
  end

  def datalayer_user_params
    return {} unless current_user

    { user_id: current_user.id }
  end

  def current_datalayer_config
    DATALAYER_EVENTS_REF[controller_name.to_sym][action_name.to_sym]
  end

  def current_datalayer_event
    current_datalayer_config[:event]
  end

  def current_datalayer_payload
    current_datalayer_config[:payload]
  end

  # to implement in individual classes
  def datalayer_payload
    case current_datalayer_payload
    when nil
      {}
    when :items
      { ecommerce: items_payload }
    when :item
      { ecommerce: item_payload }
    when :cart
      { ecommerce: cart_payload }
    end
  end

  def item_payload
    return {} unless product

    {
      items: [product.build_for_gtm]
    }
  end

  def items_payload
    return [] unless products

    {
      items: products.map(&:build_for_gtm)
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
