class PaymentLinksController < ApplicationController
  skip_before_action :authenticate_user!

  def create
    # pass a list of product_ids
    # if pass a predefined email we prefill with email
    # pass success or cancel_url
    # locale
    # metadata (session_id)
    render 'checkouts/checkout'
  end

  private

  def prevent_administrator_checkout
    flash[:notice] = I18n.t('funnels.errors.buy_as_admin')
    program = Product.find(
      checkout_params.first[:product_id]
    ).item
    redirect_to program_path(program.id)
  end

  def checkout_params
    return [] unless params[:checkout].present?

    if params[:checkout]['product_id'].starts_with?('product')
      session_id = params[:checkout]['product_id'].split('-').last
      product_id = params[:checkout]['product_id'].split('-')[1]
      # TODO: change how this works :( should be completely rethought to handle default program price
      params[:checkout]['product_id'] = product_id
      params[:checkout]['session_id'] = session_id
    end
    [params[:checkout].permit(%i[product_id session_id]).to_h.symbolize_keys]
  end
end
