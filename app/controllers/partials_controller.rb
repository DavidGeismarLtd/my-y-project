# this should probably be in a sessions controller
class PartialsController < ApplicationController
  include ModalSupport
  helper_method :product, :learning_item
  # no problem because only post / no get
  skip_for_modal_methods(%i[sessions_modal])
  skip_before_action :authenticate_user!
  layout false

  def sessions_modal
    # binding.pry
  end

  private

  def program
    @program ||= product.three_sixty_learning_program
  end

  def learning_item
    @learning_item ||= GlobalID::Locator.locate(params[:learning_item_global_id])
  end

  def organization
    @organization ||= Organization.find(params[:organization_id])
  end

  def product
    @product ||= Product.find(params[:product_id])
  end
end
