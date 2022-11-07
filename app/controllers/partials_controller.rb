class PartialsController < ApplicationController
  helper_method :product, :learning_item
  # no problem because only post / no get
  skip_before_action(*SKIP_BEFORE_FILTERS_MODAL)
  skip_before_action :authenticate_user!
  layout false

  def sessions_modal; end

  private

  def program
    @program ||= product.program
  end

  def learning_item
    @learning_item ||= GlobalID::Locator.locate(params[:learning_item_global_id])
  end

  def organization
    @organization ||= Organization.find(params[:organization_id])
  end

  def product
    @product ||= Product.find(params[:product_id]).decorate
  end
end
